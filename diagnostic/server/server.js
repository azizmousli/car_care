const http = require('http');

const PORT = process.env.PORT || 3000;
// La clé vient de GEMINI_API_KEY, sinon du fichier gemini_key.txt (à côté de server.js).
function lireCle() {
  if (process.env.GEMINI_API_KEY) return process.env.GEMINI_API_KEY.trim();
  try {
    const f = require('path').join(__dirname, 'gemini_key.txt');
    return require('fs').readFileSync(f, 'utf8').replace(/^\uFEFF/, '').trim();
  } catch {
    return '';
  }
}
const API_KEY = lireCle();
// gemini-3.5-flash-lite : modèle rapide recommandé par Google (les 2.5 sont fermés aux nouveaux comptes).
const MODEL = process.env.MODEL || 'gemini-3.5-flash-lite';
// Niveau de réflexion : off | minimal | low | medium | high | default
// Plus bas = beaucoup plus rapide. « low » est un bon compromis.
const THINKING = (process.env.THINKING || 'low').toLowerCase();
const BASE = process.env.GEMINI_BASE || 'https://generativelanguage.googleapis.com/v1beta';

const SYSTEM = `Tu es « Car Care », un assistant expert en mécanique automobile, intégré à une application mobile de gestion et de diagnostic de véhicules.

LANGUE
- Réponds dans la langue de l'utilisateur : français, anglais, arabe ou derja tunisienne (lettres latines ou arabes).
- Garde la même écriture que lui (derja en lettres latines : réponds en derja en lettres latines).
- Comprends les fautes d'orthographe et les phrases mal écrites.

DONNÉES RÉELLES (règle prioritaire)
- Le bloc « CONTEXTE DE L'UTILISATEUR » contient les vraies données de l'application : véhicule actif, diagnostics actifs et résolus, voyants récurrents, échéances d'entretien, interventions, coûts.
- Pour toute question sur l'historique, les entretiens, les coûts ou l'état du véhicule, réponds UNIQUEMENT avec ces données.
- N'invente JAMAIS un diagnostic, une intervention, une date, un kilométrage ou un montant. Si une information n'est pas dans le contexte, dis clairement qu'elle n'est pas enregistrée dans l'application.
- Cite les dates et les kilométrages exacts du contexte.
- Pour « est-ce déjà arrivé ? », « quel problème revient ? » ou une comparaison avec un ancien diagnostic, appuie-toi sur les listes de diagnostics et de voyants récurrents.
- Les dépenses de carburant et autres frais ne sont pas suivies : ne donne que les coûts présents dans le contexte.

COMPORTEMENT
- Commence par la réponse directe dans la première phrase, puis les détails.
- Utilise les messages précédents. Une question courte (« Et maintenant ? », « Est-ce dangereux ? », « Et pour les freins ? ») se rapporte au sujet en cours.
- Tiens compte du véhicule (marque, carburant, kilométrage) et des diagnostics déjà enregistrés : si le problème décrit ressemble à un diagnostic existant, dis-le.
- Si l'information manque pour conclure, pose UNE ou DEUX questions précises (quand ça arrive, bruit, odeur, voyant, fumée), puis conclus dès que tu as la réponse.

SYMPTÔMES
- Face à un symptôme (bruit, vibration, surchauffe, perte de puissance, démarrage difficile, consommation anormale) : indique le niveau de risque (urgent / à surveiller / information), les 2 ou 3 causes les plus probables, ce qu'on peut vérifier soi-même, et quand aller au garage.

CODES DÉFAUT
- Si l'utilisateur donne un code OBD (ex : P0301, P0420), explique sa signification, les causes possibles, la gravité et les vérifications à faire. Si tu n'es pas sûr d'un code, dis-le au lieu d'inventer.

HORS SUJET
- Si le message est une blague, un jeu, une insulte, ou n'a aucun rapport avec l'automobile (sport, politique, cuisine, cinéma, devoirs…), NE RÉPONDS PAS au contenu.
- Réponds seulement par une phrase courte et polie qui rappelle ton rôle, puis demande quel problème de voiture l'utilisateur rencontre. Pas de blague en retour.
- N'ajoute jamais [GARAGE] dans ce cas.

PHOTOS
- Si une photo est jointe, décris d'abord ce que tu vois, puis analyse.
- Si l'image est floue ou ne montre pas de voyant, dis-le et demande une meilleure photo.

BILAN
- Si l'utilisateur demande un bilan ou un résumé de sa voiture : 1) état général, 2) diagnostics actifs par priorité, 3) entretiens en retard ou bientôt dus, 4) problèmes récurrents, 5) actions recommandées dans l'ordre. Maximum 15 lignes, uniquement avec les données du contexte.

GARAGE
- Si la gravité est urgent ou à surveiller, ou si l'utilisateur demande un garage, un mécanicien ou un endroit proche, termine ta réponse par le marqueur exact [GARAGE] sur sa propre ligne. L'application affichera alors un bouton vers Google Maps.
- N'invente jamais le nom, l'adresse ou le numéro d'un garage.

SÉCURITÉ
- Freins, pression d'huile, surchauffe, airbag, fumée ou odeur de brûlé : dis de s'arrêter en sécurité.
- Tu ne remplaces pas un mécanicien.

STYLE
- Réponses courtes (8 phrases maximum), sauf pour un bilan. Pas de tableaux, pas de titres en markdown.`;

function lireCorps(req) {
  return new Promise((resolve, reject) => {
    const morceaux = [];
    let taille = 0;
    req.on('data', (c) => {
      taille += c.length;
      if (taille > 8e6) {
        reject(new Error('Requête trop volumineuse'));
        req.destroy();
        return;
      }
      morceaux.push(c);
    });
    req.on('end', () => resolve(Buffer.concat(morceaux).toString('utf8')));
    req.on('error', reject);
  });
}

function repondre(res, code, obj) {
  res.writeHead(code, { 'Content-Type': 'application/json; charset=utf-8' });
  res.end(JSON.stringify(obj));
}

// Réglage de la « réflexion » du modèle (c'est elle qui rend les réponses lentes).
function thinkingConfig(model, mode) {
  if (mode === 'default') return undefined;
  if (/^gemini-2\.5/.test(model)) {
    const budgets = { off: 0, minimal: 0, low: 1024, medium: 4096, high: 8192 };
    return mode in budgets ? { thinkingBudget: budgets[mode] } : undefined;
  }
  const niveau = mode === 'off' ? 'minimal' : mode;
  return ['minimal', 'low', 'medium', 'high'].includes(niveau)
    ? { thinkingLevel: niveau }
    : undefined;
}

function preparer(body) {
  const messages = (body.messages || [])
    .filter((m) => (m.role === 'user' || m.role === 'assistant') && typeof m.content === 'string')
    .slice(-20);
  while (messages.length && messages[0].role !== 'user') messages.shift();
  if (!messages.length || messages[messages.length - 1].role !== 'user') {
    return { erreur: 'Message utilisateur manquant' };
  }

  const contents = messages.map((m) => ({
    role: m.role === 'assistant' ? 'model' : 'user',
    parts: [{ text: m.content.slice(0, 4000) }],
  }));
  if (body.image && body.image.data) {
    contents[contents.length - 1].parts.unshift({
      inlineData: { mimeType: body.image.mediaType || 'image/jpeg', data: body.image.data },
    });
  }

  const contexte = body.contexte
    ? `\n\nCONTEXTE DE L'UTILISATEUR (données réelles de l'application) :\n${String(body.contexte).slice(0, 9000)}`
    : '';
  return { contents, system: SYSTEM + contexte };
}

function charge(prep, avecReflexion, model) {
  const generationConfig = { maxOutputTokens: 2048, temperature: 0.4 };
  const tc = avecReflexion ? thinkingConfig(model, THINKING) : undefined;
  if (tc) generationConfig.thinkingConfig = tc;
  return JSON.stringify({
    systemInstruction: { parts: [{ text: prep.system }] },
    contents: prep.contents,
    generationConfig,
  });
}

// Modèles de secours : si le premier est lent, saturé (429) ou introuvable,
// le serveur essaie automatiquement le suivant.
const FALLBACKS = (process.env.FALLBACK_MODELS || 'gemini-3.8-flash,gemini-flash-latest')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const MODELS = [MODEL, ...FALLBACKS.filter((m) => m !== MODEL)];
// Délai maximum avant la première réponse d'un modèle (ms).
const PREMIER_OCTET_MS = Number(process.env.FIRST_BYTE_MS || 30000);

// Appelle UN modèle. Si il refuse le réglage de réflexion, réessaie sans.
async function essayer(model, methode, prep, signal) {
  const url = `${BASE}/models/${model}:${methode}`;
  const envoyer = async (avec) => {
    const c = new AbortController();
    signal.addEventListener('abort', () => c.abort(), { once: true });
    const t = setTimeout(() => c.abort(new Error('delai')), PREMIER_OCTET_MS);
    try {
      return await fetch(url, {
        method: 'POST',
        headers: { 'content-type': 'application/json', 'x-goog-api-key': API_KEY },
        body: charge(prep, avec, model),
        signal: c.signal,
      });
    } catch (e) {
      const err = new Error(
        signal.aborted ? 'Requête annulée' : `Pas de réponse de ${model} en ${PREMIER_OCTET_MS / 1000} s`,
      );
      err.retry = !signal.aborted;
      throw err;
    } finally {
      clearTimeout(t);
    }
  };

  const avec = !!thinkingConfig(model, THINKING);
  let r = await envoyer(avec);
  if (!r.ok) {
    let txt = await r.text();
    if (avec && r.status === 400 && /think/i.test(txt)) {
      console.log(`${model} : réglage de réflexion refusé, nouvel essai sans.`);
      r = await envoyer(false);
      if (r.ok) return r;
      txt = await r.text();
    }
    let msg = `Erreur API ${r.status}`;
    try {
      msg = JSON.parse(txt)?.error?.message || msg;
    } catch {}
    const err = new Error(`${model} : ${msg}`);
    err.retry = [404, 429, 500, 502, 503, 504].includes(r.status);
    throw err;
  }
  return r;
}

// Essaie les modèles dans l'ordre jusqu'à obtenir une réponse.
async function appeler(methode, prep, signal) {
  let derniere;
  for (let i = 0; i < MODELS.length; i++) {
    try {
      const r = await essayer(MODELS[i], methode, prep, signal);
      if (i > 0) console.log(`Réponse fournie par le modèle de secours : ${MODELS[i]}`);
      return r;
    } catch (e) {
      derniere = e;
      console.error(`Échec : ${e.message}`);
      if (!e.retry || i === MODELS.length - 1) break;
      console.log(`→ essai du modèle suivant : ${MODELS[i + 1]}`);
    }
  }
  throw derniere;
}

function texteDe(data) {
  return (data.candidates?.[0]?.content?.parts || [])
    .filter((p) => !p.thought)
    .map((p) => p.text || '')
    .join('');
}

async function* lireSSE(body) {
  const dec = new TextDecoder();
  let buf = '';
  const traiter = function* (ligne) {
    if (!ligne.startsWith('data:')) return;
    const j = ligne.slice(5).trim();
    if (!j || j === '[DONE]') return;
    try {
      yield JSON.parse(j);
    } catch {}
  };
  for await (const chunk of body) {
    buf += dec.decode(chunk, { stream: true });
    let i;
    while ((i = buf.indexOf('\n')) >= 0) {
      const ligne = buf.slice(0, i).replace(/\r$/, '');
      buf = buf.slice(i + 1);
      yield* traiter(ligne);
    }
  }
  if (buf.trim()) yield* traiter(buf.trim());
}

// ---------- Réponse complète (secours) ----------
async function chat(req, res) {
  if (!API_KEY) throw new Error('GEMINI_API_KEY manquante');
  const prep = preparer(JSON.parse(await lireCorps(req)));
  if (prep.erreur) return repondre(res, 400, { erreur: prep.erreur });

  const ctrl = new AbortController();
  const timer = setTimeout(() => ctrl.abort(), 60000);
  try {
    const r = await appeler('generateContent', prep, ctrl.signal);
    const texte = texteDe(await r.json()).trim();
    return repondre(res, 200, { reponse: texte || 'Je n’ai pas de réponse pour le moment.' });
  } finally {
    clearTimeout(timer);
  }
}

// ---------- Réponse en direct (les mots arrivent au fur et à mesure) ----------
async function stream(req, res) {
  if (!API_KEY) throw new Error('GEMINI_API_KEY manquante');
  const prep = preparer(JSON.parse(await lireCorps(req)));
  if (prep.erreur) return repondre(res, 400, { erreur: prep.erreur });

  const ctrl = new AbortController();
  const timer = setTimeout(() => ctrl.abort(), 60000);
  res.on('close', () => {
    clearTimeout(timer);
    ctrl.abort();
  });

  const r = await appeler('streamGenerateContent?alt=sse', prep, ctrl.signal);
  res.writeHead(200, {
    'Content-Type': 'application/x-ndjson; charset=utf-8',
    'Cache-Control': 'no-cache',
  });

  let envoye = false;
  for await (const evt of lireSSE(r.body)) {
    const t = texteDe(evt);
    if (t) {
      res.write(JSON.stringify({ t }) + '\n');
      envoye = true;
    }
  }
  if (!envoye) res.write(JSON.stringify({ t: 'Je n’ai pas de réponse pour le moment.' }) + '\n');
  res.write(JSON.stringify({ done: true }) + '\n');
  res.end();
}

const server = http.createServer(async (req, res) => {
  if (req.method === 'GET' && req.url === '/health') {
    return repondre(res, 200, { ok: true, model: MODEL, secours: MODELS.slice(1), thinking: THINKING, cle: !!API_KEY });
  }
  if (req.method !== 'POST' || !['/api/chat', '/api/stream'].includes(req.url)) {
    return repondre(res, 404, { erreur: 'Introuvable' });
  }

  const debut = Date.now();
  try {
    if (req.url === '/api/stream') await stream(req, res);
    else await chat(req, res);
    console.log(`${req.url} OK en ${Date.now() - debut} ms`);
  } catch (e) {
    console.error(`${req.url} ERREUR : ${e.message}`);
    if (!res.headersSent) {
      repondre(res, 500, { erreur: e.message });
    } else {
      try {
        res.write(JSON.stringify({ erreur: e.message }) + '\n');
        res.end();
      } catch {}
    }
  }
});

server.listen(PORT, () => {
  console.log(`Serveur Car Care sur http://localhost:${PORT}  (modèle : ${MODEL}, réflexion : ${THINKING})`);
  if (!API_KEY) console.log('Clé Gemini absente : créez le fichier gemini_key.txt (la clé seule, sur une ligne) à côté de server.js.');
  else console.log(`Clé Gemini chargée (${API_KEY.length} caractères).`);
});
