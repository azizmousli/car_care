// Test automatique du serveur Car Care.  Utilisation :  node diag.js
// (le serveur doit déjà tourner dans une autre fenêtre)
const BASE = process.argv[2] || 'http://localhost:3000';

async function main() {
  console.log('=== Test du serveur :', BASE, '===\n');

  // 1. Le serveur répond-il ?
  let sante;
  try {
    const r = await fetch(`${BASE}/health`, { signal: AbortSignal.timeout(5000) });
    sante = await r.json();
  } catch (e) {
    console.log('1) /health : ÉCHEC -', e.message);
    console.log('\nVERDICT : le serveur ne tourne pas, ou pas sur ce port.');
    console.log('→ Dans la fenêtre du serveur : node server.js');
    return;
  }
  console.log('1) /health : OK', JSON.stringify(sante));
  if (!sante.cle) {
    console.log('\nVERDICT : le serveur n\'a pas de clé Gemini.');
    console.log('→ Arrête le serveur (Ctrl+C), puis :');
    console.log('   $env:GEMINI_API_KEY = "TA_CLE"   puis   node server.js');
    return;
  }
  if (!sante.secours) {
    console.log('\nATTENTION : c\'est l\'ANCIEN serveur (pas de modèles de secours).');
    console.log('→ Get-Process node | Stop-Process -Force   puis relance node server.js');
  }

  // 2. La route de streaming + Gemini
  const debut = Date.now();
  let premier = null;
  let texte = '';
  let erreur = null;
  try {
    const r = await fetch(`${BASE}/api/stream`, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({
        messages: [{ role: 'user', content: 'Voyant huile allumé, que faire ?' }],
        contexte: 'Véhicule actif : Test (2020), 100000 km, diesel.',
      }),
      signal: AbortSignal.timeout(70000),
    });
    if (!r.ok) {
      const t = await r.text();
      erreur = `HTTP ${r.status} : ${t.slice(0, 400)}`;
    } else {
      const dec = new TextDecoder();
      let buf = '';
      for await (const c of r.body) {
        buf += dec.decode(c, { stream: true });
        let i;
        while ((i = buf.indexOf('\n')) >= 0) {
          const l = buf.slice(0, i).trim();
          buf = buf.slice(i + 1);
          if (!l) continue;
          const m = JSON.parse(l);
          if (m.erreur) erreur = m.erreur;
          if (m.t) {
            if (premier === null) premier = Date.now() - debut;
            texte += m.t;
          }
        }
      }
    }
  } catch (e) {
    erreur = e.message;
  }

  if (erreur) {
    console.log('2) /api/stream : ÉCHEC -', erreur.slice(0, 500));
    console.log('\nVERDICT :');
    if (/404|Introuvable/.test(erreur)) console.log('→ Ancien serveur. Get-Process node | Stop-Process -Force puis node server.js');
    else if (/quota|429|exceeded/i.test(erreur)) console.log('→ Quota gratuit Gemini épuisé pour tous les modèles. Attends demain, ou crée une NOUVELLE clé avec un NOUVEAU projet dans AI Studio.');
    else if (/API key|API_KEY|403|permission|invalid/i.test(erreur)) console.log('→ Clé Gemini refusée. Crée une nouvelle clé dans https://aistudio.google.com/apikey');
    else if (/demand|503|overloaded/i.test(erreur)) console.log('→ Gemini saturé. Réessaie dans quelques minutes.');
    else console.log('→ Envoie-moi cette ligne (sans la clé).');
    return;
  }

  console.log(`2) /api/stream : OK  (1er mot après ${premier} ms, total ${Date.now() - debut} ms)`);
  console.log('   Réponse :', texte.slice(0, 200).replace(/\n/g, ' '), '...');
  console.log('\nVERDICT : le serveur et Gemini marchent.');
  console.log('→ Le problème est entre le téléphone et le PC.');
  console.log('   Sur le téléphone, Chrome doit ouvrir  <kApiBase>/health  (voir lib/config.dart).');
}

main();
