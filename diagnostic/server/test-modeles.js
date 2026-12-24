const key = process.env.GEMINI_API_KEY;
const modeles = [
  'gemini-3.5-flash-lite',
  'gemini-3.1-flash-lite',
  'gemini-flash-lite-latest',
  'gemini-3.8-flash',
  'gemini-3.7-flash',
  'gemini-3.5-flash',
  'gemini-flash-latest',
];
(async () => {
  for (const m of modeles) {
    const t = Date.now();
    try {
      const r = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${m}:generateContent`,
        {
          method: 'POST',
          headers: { 'content-type': 'application/json', 'x-goog-api-key': key },
          body: JSON.stringify({
            contents: [{ role: 'user', parts: [{ text: 'Dis bonjour en une phrase.' }] }],
            generationConfig: { maxOutputTokens: 200 },
          }),
          signal: AbortSignal.timeout(40000),
        }
      );
      const d = await r.json();
      const ms = Date.now() - t;
      if (r.ok) {
        const txt = (d.candidates?.[0]?.content?.parts || [])
          .filter((p) => p.text && !p.thought).map((p) => p.text).join(' ').slice(0, 60);
        console.log('OK    ', m, ms + ' ms', '|', txt);
      } else {
        console.log('REFUSE', m, r.status, (d.error?.message || '').slice(0, 90));
      }
    } catch (e) {
      console.log('ERREUR', m, (Date.now() - t) + ' ms', e.cause?.code || e.message);
    }
  }
})();
