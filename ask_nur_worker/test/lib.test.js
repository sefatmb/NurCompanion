import { test } from 'node:test';
import assert from 'node:assert/strict';

import {
  MAX_SOURCES,
  MAX_TERMS,
  cleanTerms,
  fixText,
  mergeInTurn,
  parseGeminiJson,
  renumberCitations,
  sunnahLink,
  toHadithSource,
  toVerseSource,
} from '../src/lib.js';

const rawHadith = (collection, n, english = 'Narrated X: The Prophet said something about prayer') => ({
  id: `${collection}-${n}`,
  collection,
  collection_name: collection === 'nasai' ? "Sunan an-Nasa'i" : collection,
  hadithnumber: n,
  english,
  arabic: 'نص',
  grade: 'Sahih',
});

const src = (id) => ({ id, kind: 'hadith', citation: id, text: 'x' });

test('fixText repairs UTF-8 read as Latin-1 and drops broken characters', () => {
  assert.equal(fixText('Messenger of Allah (ï·º) said'), 'Messenger of Allah (ﷺ) said');
  assert.equal(fixText('And spend in the way of AllÄ\uDC81h'), 'And spend in the way of Allāh');
  assert.equal(fixText('a\uDC9Db'), 'ab');
  assert.equal(fixText('café au lait'), 'café au lait'); // real accents stay
  assert.equal(fixText(undefined), '');
});

test('sunnahLink links directly only for collections whose numbers were checked', () => {
  assert.deepEqual(sunnahLink('bukhari', '4343', 'x'), { url: 'https://sunnah.com/bukhari:4343', direct: true });
  const muslim = sunnahLink('muslim', '1419', 'Narrated Abdullah: He who missed his afternoon prayer');
  assert.equal(muslim.direct, false);
  assert.equal(muslim.url, 'https://sunnah.com/search?q=He%20who%20missed%20his%20afternoon%20prayer');
});

test('cleanTerms keeps short lowercase English terms, no repeats, at most MAX_TERMS', () => {
  assert.deepEqual(cleanTerms(['Intoxicant', 'intoxicant', 'a', 'harm', 'four word long term', 7, 'kill yourselves']),
    ['intoxicant', 'harm', 'kill yourselves']);
  assert.equal(cleanTerms(['one', 'two', 'three', 'four', 'five', 'six', 'seven']).length, MAX_TERMS);
  assert.deepEqual(cleanTerms(undefined), []);
});

test('toHadithSource keeps the citation, grade and link the app shows', () => {
  const h = toHadithSource(rawHadith('nasai', 5603, 'Narrated Y: Do not drink any intoxicant (ï·º)'));
  assert.equal(h.id, 'hadith:nasai:5603');
  assert.equal(h.kind, 'hadith');
  assert.equal(h.citation, "Sunan an-Nasa'i 5603");
  assert.equal(h.grade, 'Sahih');
  assert.equal(h.foundIn, 'UmmahAPI Hadith');
  assert.equal(h.url, 'https://sunnah.com/nasai:5603');
  assert.equal(h.urlLabel, 'Read on sunnah.com');
  assert.ok(h.text.endsWith('(ﷺ)'));
  assert.equal(toHadithSource(rawHadith('muslim', 1)).urlLabel, 'Search on sunnah.com');
});

test('toVerseSource cites surah:ayah and links to quran.com', () => {
  const v = toVerseSource({
    verse_key: '2:195', surah_number: 2, surah_name: 'Al-Baqarah', ayah: 195,
    translation: 'And spend in the way of AllÄ\uDC81h and do not throw yourselves into destruction',
  });
  assert.equal(v.id, 'quran:2:195');
  assert.equal(v.kind, 'quran');
  assert.equal(v.citation, 'Quran 2:195 (Al-Baqarah)');
  assert.equal(v.grade, null);
  assert.equal(v.foundIn, 'UmmahAPI Quran');
  assert.equal(v.url, 'https://quran.com/2/195');
  assert.ok(v.text.startsWith('And spend in the way of Allāh'));
});

test('mergeInTurn takes lists in turn, drops duplicates, caps the list', () => {
  const a = [src('b1'), src('b2')];
  const b = [src('b1'), src('m9')];
  assert.deepEqual(mergeInTurn([a, b], 10).map((s) => s.id), ['b1', 'b2', 'm9']);
  assert.equal(mergeInTurn([Array.from({ length: 100 }, (_, i) => src(`t${i}`))], 25).length, 25);
  assert.deepEqual(mergeInTurn([], 5), []);
});

test('renumberCitations keeps only real sources and numbers them in order of use', () => {
  const byKey = new Map([['S1', src('q1')], ['S2', src('h2')], ['S3', src('h3')]]);
  const { answer, sources } = renumberCitations(
    'No text names smoking [S99]. Do not throw yourselves into destruction [S3]. Every intoxicant is forbidden [s2, S3] .',
    byKey,
  );
  assert.equal(answer, 'No text names smoking. Do not throw yourselves into destruction [1]. Every intoxicant is forbidden [1][2].');
  assert.deepEqual(sources.map((s) => [s.number, s.id]), [[1, 'h3'], [2, 'h2']]);
});

test('renumberCitations stops at MAX_SOURCES and handles empty answers', () => {
  const byKey = new Map(Array.from({ length: 12 }, (_, i) => [`S${i + 1}`, src(`x${i + 1}`)]));
  const text = Array.from({ length: 12 }, (_, i) => `Point [S${i + 1}].`).join(' ');
  const { sources } = renumberCitations(text, byKey);
  assert.equal(sources.length, MAX_SOURCES);
  assert.deepEqual(renumberCitations(undefined, byKey), { answer: '', sources: [] });
});

test('parseGeminiJson reads the text parts and skips thought parts', () => {
  const body = { candidates: [{ content: { parts: [{ text: 'thinking...', thought: true }, { text: '{"a":' }, { text: '1}' }] } }] };
  assert.deepEqual(parseGeminiJson(body), { a: 1 });
  assert.throws(() => parseGeminiJson({}), /no content/);
});
