// Pure helpers for the Ask Nur server (no network), so they can be unit-tested.

/** Hadith collections whose numbers were checked against sunnah.com links. */
export const DIRECT_LINK_COLLECTIONS = new Set(['bukhari', 'abudawud', 'tirmidhi', 'nasai', 'ibnmajah']);

export const MAX_QUESTION_LENGTH = 500;
export const MAX_TERMS = 6;
export const HADITH_PER_TERM = 20;
export const VERSES_PER_TERM = 10;
export const MAX_HADITH = 45;
export const MAX_VERSES = 25;
export const MAX_SOURCES = 8;

const decoder = new TextDecoder('utf-8', { fatal: true });

/**
 * Cleans text from the databases:
 * - repairs UTF-8 that was read as Latin-1 ("ï·º" back to "ﷺ"), including bytes
 *   that arrived as escaped surrogates ("AllÄ\uDC81h" back to "Allāh"),
 * - removes any other broken (unpaired) surrogate characters,
 * - trims whitespace.
 */
export function fixText(s) {
  if (typeof s !== 'string') return '';
  let t = s.replace(/[\u00C2-\u00F4](?:[\u0080-\u00BF]|[\uDC80-\uDCBF]){1,3}/g, (run) => {
    try {
      const bytes = Uint8Array.from(run, (c) => {
        const code = c.charCodeAt(0);
        return code >= 0xdc80 && code <= 0xdcff ? code - 0xdc00 : code;
      });
      return decoder.decode(bytes);
    } catch {
      return run; // not a valid UTF-8 sequence: leave it as it was
    }
  });
  t = t.replace(/[\uD800-\uDBFF](?![\uDC00-\uDFFF])|(?<![\uD800-\uDBFF])[\uDC00-\uDFFF]/g, '');
  return t.trim();
}

/**
 * Where to read a hadith on sunnah.com. Only collections whose numbering was
 * checked get a direct link; the rest get a sunnah.com search for the text.
 */
export function sunnahLink(collection, number, englishText) {
  if (DIRECT_LINK_COLLECTIONS.has(collection) && /^\d+$/.test(String(number))) {
    return { url: `https://sunnah.com/${collection}:${number}`, direct: true };
  }
  const words = fixText(englishText)
    .replace(/^[^:]{0,80}:\s*/, '') // drop "Narrated X:" so the search uses the hadith's own words
    .split(/\s+/)
    .slice(0, 8)
    .join(' ');
  return { url: `https://sunnah.com/search?q=${encodeURIComponent(words)}`, direct: false };
}

/** Cleans search terms: lowercase English words, 1-3 words each, no repeats. */
export function cleanTerms(terms) {
  const out = [];
  for (const raw of Array.isArray(terms) ? terms : []) {
    if (typeof raw !== 'string') continue;
    const t = raw.toLowerCase().replace(/[^a-z' -]/g, ' ').replace(/\s+/g, ' ').trim();
    if (t.length < 3 || t.split(' ').length > 3 || out.includes(t)) continue;
    out.push(t);
    if (out.length === MAX_TERMS) break;
  }
  return out;
}

/** A hadith record from the database, as a source the answer can cite. */
export function toHadithSource(raw) {
  const collection = String(raw?.collection ?? '');
  const number = String(raw?.hadithnumber ?? '');
  const english = fixText(raw?.english);
  const link = sunnahLink(collection, number, english);
  const name = fixText(raw?.collection_name) || collection;
  return {
    id: `hadith:${collection}:${number}`,
    kind: 'hadith',
    citation: `${name} ${number}`,
    grade: fixText(raw?.grade) || null,
    text: english,
    foundIn: 'UmmahAPI Hadith',
    url: link.url,
    urlLabel: link.direct ? 'Read on sunnah.com' : 'Search on sunnah.com',
  };
}

/** A Quran verse from the database, as a source the answer can cite. */
export function toVerseSource(raw) {
  const surah = Number(raw?.surah_number);
  const ayah = Number(raw?.ayah);
  const name = fixText(raw?.surah_name);
  return {
    id: `quran:${surah}:${ayah}`,
    kind: 'quran',
    citation: `Quran ${surah}:${ayah}${name ? ` (${name})` : ''}`,
    grade: null,
    text: fixText(raw?.translation),
    foundIn: 'UmmahAPI Quran',
    url: `https://quran.com/${surah}/${ayah}`,
    urlLabel: 'Read on quran.com',
  };
}

/**
 * Merges several result lists: takes them in turn (round-robin) so every list
 * is represented, drops duplicates and stops at `max`.
 */
export function mergeInTurn(lists, max) {
  const seen = new Set();
  const merged = [];
  const longest = Math.max(0, ...lists.map((l) => l.length));
  for (let i = 0; i < longest && merged.length < max; i++) {
    for (const list of lists) {
      const s = list[i];
      if (!s || seen.has(s.id)) continue;
      seen.add(s.id);
      merged.push(s);
      if (merged.length === max) break;
    }
  }
  return merged;
}

/**
 * Gemini cites sources as [S3] (or [S3, S7]). This keeps only citations of
 * sources that really exist, renumbers them [1], [2], ... in the order they
 * first appear, and returns the cited sources in that order. Sources Gemini
 * listed as used but never cited in the text are not shown.
 */
export function renumberCitations(answer, sourcesByKey) {
  const order = [];
  const text = String(answer ?? '').replace(/\[\s*(S\d+(?:\s*[,;]\s*S\d+)*)\s*\]/gi, (_, group) => {
    const nums = [];
    for (const key of group.split(/[,;]/).map((k) => k.trim().toUpperCase())) {
      const source = sourcesByKey.get(key);
      if (!source) continue;
      let n = order.indexOf(source) + 1;
      if (n === 0) {
        if (order.length === MAX_SOURCES) continue;
        order.push(source);
        n = order.length;
      }
      if (!nums.includes(n)) nums.push(n);
    }
    return nums.sort((a, b) => a - b).map((n) => `[${n}]`).join('');
  });
  const cleaned = text.replace(/\s+([.,;:])/g, '$1').replace(/\s{2,}/g, ' ').trim();
  return { answer: cleaned, sources: order.map((s, i) => ({ number: i + 1, ...s })) };
}

/** Pulls the JSON text out of a Gemini generateContent response and parses it. */
export function parseGeminiJson(body) {
  const parts = body?.candidates?.[0]?.content?.parts;
  if (!Array.isArray(parts)) throw new Error('Gemini returned no content');
  const text = parts
    .filter((p) => typeof p?.text === 'string' && !p.thought)
    .map((p) => p.text)
    .join('');
  return JSON.parse(text);
}
