# Ask Nur server

The server behind the app's Ask Nur screen. It runs free on Cloudflare Workers.

For each question:

1. **Google Gemini** turns the question into English search words: the topic itself, plus the wider principles Islamic sources use for it (smoking becomes harm, intoxicant, destruction, waste), so related texts are found even when nothing names the topic.
2. The **UmmahAPI** Quran and hadith databases (ummahapi.com) are searched online with those words.
3. Gemini writes **one paragraph** that answers the question using only the verses and hadith that were found, marking each point with its source, like [1].
4. The app shows the paragraph and, under it, the sources it cites: surah and verse or collection and number, the hadith grade, the database it was found in, and a quran.com or sunnah.com link.

The server drops any citation Gemini makes to a source that was not found, so the reference list only has real search results. Messages about self-harm get a safety message (999) instead. Without a Gemini key the server answers "Ask Nur's AI is not set up on the server yet."

## One-time setup

You need:

- a free **Gemini API key** from https://aistudio.google.com (sign in with Google, then "Get API key");
- a free **Cloudflare account** from https://dash.cloudflare.com/sign-up.

Run these in a terminal in this folder (`ask_nur_worker`):

```
npm install                            # first time only
npx wrangler login                     # opens the browser to sign in to Cloudflare
npx wrangler secret put GEMINI_API_KEY # paste the Gemini key when asked (it is not shown)
npx wrangler deploy                    # prints the server address, https://ask-nur.<name>.workers.dev
```

Never put the key in the app, in `wrangler.toml` or in a chat. Cloudflare keeps it as a secret.

Then build the app with that address (from the `NurCompanion` folder):

```
flutter run --dart-define=ASK_NUR_SERVER=https://ask-nur.<name>.workers.dev
```

To make it the default so the flag isn't needed, put the address in `askNurServerUrl` in `NurCompanion/lib/services/ask_nur_api.dart`.

## Testing on this computer

```
npm test                       # unit tests
copy .dev.vars.example .dev.vars   # then put your Gemini key in .dev.vars (never share this file)
npm run dev                    # local server on http://127.0.0.1:8787
```

The Android emulator reaches the local server at `http://10.0.2.2:8787` (debug builds only):

```
flutter run --dart-define=ASK_NUR_SERVER=http://10.0.2.2:8787
```

Try it without the app:

```
curl -X POST http://127.0.0.1:8787/ask -H "content-type: application/json" -d "{\"question\": \"Is smoking haram?\"}"
```

## Settings (`wrangler.toml`)

- `GEMINI_MODELS`: the Gemini models to use, in order (free tier). Google's free models are often busy, so when one fails or is slow the next is tried. Each question uses two Gemini requests. Google renames models now and then; the list of names your key can use is at `https://generativelanguage.googleapis.com/v1beta/models` (send the key in the `x-goog-api-key` header).
- `UMMAH_API`: the Quran and hadith database address.

## Limits

- Gemini's free tier has daily request limits, and Google may use what is sent to it to improve its products (the app's Privacy screen says so).
- Cloudflare's free plan allows 100,000 requests a day.
- UmmahAPI is an independent free service, not an official one. If it closes, change `UMMAH_API`, `searchQuran` and `searchHadith` in `src/index.js`.
- The answer is written by an AI from search results; it can be wrong, which is why every point shows its source.
- Hadith numbers link straight to sunnah.com for Bukhari, Abu Dawud, Tirmidhi, Nasa'i and Ibn Majah, which were checked. Muslim, Malik and the 40-hadith collections are numbered differently there, so their links search sunnah.com for the text.
