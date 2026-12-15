---
tags:
  - chatbots
  - voice
  - multimodal
  - course/iisdt-ai-chatbot
aliases:
  - Voice Bots
  - IISDT Chatbot Module 6
source: "IISDT - Diploma in AI Powered Chatbot Development, Module 6"
module: 6
created: 2026-12-11
---

# Voice and Multimodal Chatbots

Bots you talk to and bots that see: the voice pipeline (wake word, speech recognition, understanding, speech synthesis), how to measure it, voice UX, voice platforms, and multimodal bots that mix voice, text, images and screens.

**Previous:** [[Programming for Chatbot Development]]

> [!abstract] At a glance
> - Voice pipeline: **wake word → ASR** (speech-to-text) **→ NLU → dialogue → TTS** (text-to-speech). Every stage adds delay; users notice anything over about a second (rule of thumb, not checked).
> - Measure ASR with **WER** (word error rate), and TTS with **MOS** (listener ratings).
> - **Multimodal** = more than one kind of input or output: voice + screen, photo + question.
> - Outdated in the course: **Google Conversational Actions / Actions SDK** (shut down 2023), **Google Assistant** (being replaced by Gemini), **Cortana** (discontinued), **DeepSpeech** (archived).
> - Newer option: **speech-to-speech** models that listen and talk directly, without separate ASR and TTS steps.

```mermaid
flowchart LR
  MIC((Microphone)):::key --> WW[Wake word]
  WW --> ASR[ASR: speech to text]
  ASR --> NLU[NLU: intent + slots]
  NLU --> DM[Dialogue manager + backend]
  DM --> NLG[Reply text]
  NLG --> TTS[TTS: text to speech]
  TTS --> SPK((Speaker)):::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

> [!example] Running example: CanteenGo by voice (made up)
> A student says to a kiosk at the canteen counter: "Two masala dosa at one pm please." The kiosk shows the order on screen and says "Two masala dosas for one pm, that's ₹120. Shall I confirm?"

---

## Voice interfaces and assistants

> [!note] Standard definition
> "A voice user interface (VUI) enables spoken human interaction with computers, using speech recognition to understand spoken commands and answer questions, and typically text to speech to play a reply." ([Wikipedia: Voice user interface](https://en.wikipedia.org/wiki/Voice_user_interface))

| Assistant | Company | Status (checked Dec 2026) |
|---|---|---|
| Alexa | Amazon | Active |
| Siri | Apple | Not checked |
| ~~Google Assistant~~ | Google | ⏭ outdated → Gemini on most phones and Nest devices |
| ~~Cortana~~ | Microsoft | ⏭ outdated: discontinued |
| Bixby | Samsung | Not checked |

> [!quote]- ⏭ Outdated, skip: Google Assistant and Cortana as current assistants
> - **Google Assistant:** no longer supported on Android 9 and higher, iOS and Nest devices, "being mostly replaced by Gemini" ([Wikipedia: Google Assistant](https://en.wikipedia.org/wiki/Google_Assistant)).
> - **Cortana:** "a deprecated and discontinued virtual assistant developed by Microsoft" ([Wikipedia: Cortana](https://en.wikipedia.org/wiki/Cortana_(virtual_assistant))).

> [!tip] ✅ Use today instead
> **Gemini** on Google devices. Treat Cortana as history: the source names no direct successor.

## Speech recognition (ASR)

> [!note] Standard definition
> **Speech recognition:** "a sub-field of computational linguistics concerned with methods and technologies that translate spoken language into text or other interpretable forms." ([Wikipedia](https://en.wikipedia.org/wiki/Speech_recognition))
> **Keyword spotting** (wake word detection) "deals with the identification of keywords in utterances." ([Wikipedia](https://en.wikipedia.org/wiki/Keyword_spotting))

> [!success] In simple words
> **ASR** (automatic speech recognition) turns your voice into text. A small, always-on **wake-word** model listens only for "Alexa" or "Hey CanteenGo", so the big ASR model runs only after it hears that.

**How ASR works:** audio → features (MFCCs or spectrograms, like a picture of sound; the course's `librosa` code computes these) → acoustic model → text. Modern systems do it with one end-to-end neural network.

| Engine | Type | Status (checked Dec 2026) |
|---|---|---|
| **Whisper** (OpenAI) | Open source, multilingual; released September 2022 | Active ([openai/whisper](https://github.com/openai/whisper)) |
| Google Cloud Speech-to-Text, Azure Speech, Amazon Transcribe | Cloud APIs | Not checked individually |
| wav2vec 2.0 (Meta) | Self-supervised model; learns from unlabelled audio | Research model |
| Kaldi | Classic toolkit | Still updated (last commit Sep 2025), but older approach |
| ~~Mozilla DeepSpeech~~ | Open-source engine | ⏭ outdated: archived → Whisper |

> [!quote]- ⏭ Outdated, skip: Mozilla DeepSpeech
> The course lists DeepSpeech among speech recognition tools. Its repository is archived ([mozilla/DeepSpeech](https://github.com/mozilla/DeepSpeech), checked Dec 2026).

> [!tip] ✅ Use today instead
> **Whisper** to run it yourself (free, works offline, handles Hindi and other Indian languages to some degree; accuracy varies by language), or a cloud speech API for streaming results with low delay.

### Measuring ASR: word error rate

> [!note] Standard definition
> "Word error rate (WER) is a common metric of the performance of a speech recognition or machine translation system." It "typically ranges from 0 to 1, where 0 indicates that the compared pieces of text are exactly identical" ([Wikipedia: Word error rate](https://en.wikipedia.org/wiki/Word_error_rate))

> [!success] In simple words
> WER = (words substituted + deleted + inserted) ÷ words actually said. Lower is better.

> [!example] Real output (`jiwer` 4.0.0)
> | | Text |
> |---|---|
> | Said | two masala dosa at one pm please |
> | ASR heard (made up) | **to** masala **does** at **1** pm please |
>
> 3 substitutions ÷ 7 words = **WER 0.43**. After normalizing "1" → "one" before scoring: **WER 0.29**. Normalize numbers, case and punctuation before comparing, or WER counts formatting differences as errors. And "dosa" → "does" changes the order completely: WER treats every word as equally important, but your bot doesn't.

**What hurts ASR:** background noise (a busy canteen), accents, code-switching ("do dosa chahiye one pm ko"), food names that aren't in its vocabulary, and far-field microphones. Fixes: noise suppression, custom vocabulary or phrase hints (most cloud APIs offer this), and testing with real users' recordings.

## Speech synthesis (TTS)

> [!note] Standard definition
> "Speech synthesis is the artificial production of human speech." ([Wikipedia: Speech synthesis](https://en.wikipedia.org/wiki/Speech_synthesis))

| Generation | How | Sounds |
|---|---|---|
| Concatenative | Glue recorded speech fragments together | Choppy joins |
| Parametric | Generate speech from a model of the voice | Robotic |
| Neural (WaveNet 2016, Tacotron 2017 onwards) | Neural networks produce the audio | Close to human |

**Engines:** Google Cloud Text-to-Speech (the course's `from google.cloud import texttospeech` code uses its current client), Amazon Polly, Azure Speech. Open-source: Mozilla TTS and Coqui TTS are inactive (last commits November 2023 and August 2024; [mozilla/TTS](https://github.com/mozilla/TTS), [coqui-ai/TTS](https://github.com/coqui-ai/TTS)), so check for a maintained fork before you use them.

> [!note] Standard definition: SSML
> The Speech Synthesis Markup Language "is designed to provide a rich, XML-based markup language for assisting the generation of synthetic speech in Web and other applications." ([W3C: SSML 1.1](https://www.w3.org/TR/speech-synthesis11/))

SSML example (which `say-as` values work depends on the TTS engine):

```xml
<speak>
  Your order of <say-as interpret-as="cardinal">2</say-as> masala dosas
  will be ready at <say-as interpret-as="time">1:00pm</say-as>.
  <break time="300ms"/> Shall I confirm?
</speak>
```

**MOS** (mean opinion score) rates TTS quality: listeners score samples from 1 to 5, and MOS is "the arithmetic mean over all individual "values on a predefined scale"" ([Wikipedia](https://en.wikipedia.org/wiki/Mean_opinion_score)).

> [!tip] ✅ Better alternative today: speech-to-speech models
> Instead of ASR → LLM → TTS (three delays, and tone of voice is lost), realtime speech-to-speech models listen and answer in audio directly. OpenAI's deprecations page lists several `gpt-realtime` versions ([OpenAI: Deprecations](https://platform.openai.com/docs/deprecations)), so check which one is current. Use a pipeline when you need full control over each step or offline operation.

## Designing for voice

| Rule | Why | CanteenGo |
|---|---|---|
| Keep replies short | Listeners can't scroll back | "Two dosas, one pm, ₹120. Confirm?" |
| Offer at most 3 choices | People forget long spoken lists | "Dosa, idli, or coffee?" |
| Confirm before money changes hands | ASR errors are common | Repeat the order before charging |
| Let users interrupt (barge-in) | Nobody waits for a long prompt | Stop speaking when the user starts |
| Handle silence and "no match" | Users hesitate or mumble | Reprompt once, then offer the screen or a human |
| Keep latency low | Pauses feel broken | Stream ASR and TTS; say "One moment…" for slow lookups |
| Show what you heard | Lets users catch ASR errors | Show the order text on the kiosk screen |

> [!warning] Common mistake: reusing a text bot's replies for voice
> A text reply with bullet lists, links and emoji sounds terrible read aloud. Write separate voice responses, or have the LLM rewrite them for speech.

## Voice platforms

| Platform | For | Status (checked Dec 2026) |
|---|---|---|
| Alexa Skills Kit | Alexa skills | Not checked |
| SiriKit / App Intents | Siri integration in iOS apps | Not checked |
| Dialogflow, Amazon Lex V2 | Voice bots, phone bots (IVR) | Active ([[Chatbot Frameworks and Platforms]]) |
| Voiceflow | Visual voice and chat design | Not checked |
| ~~Google Actions SDK / Conversational Actions~~ | Google Assistant "Actions" | ⏭ outdated: shut down 13 June 2023 |

> [!quote]- ⏭ Outdated, skip: Actions on Google / Google Actions SDK
> The course lists the Actions SDK for building Google Assistant voice apps. Google: "the turndown is occurring on June 13, 2023" for Conversational Actions ([Google: Conversational Actions sunset](https://developers.google.com/assistant/ca-sunset)).

> [!tip] ✅ Use today instead
> For a voice bot on the phone or the web, use Dialogflow or Lex with a telephony or web-audio integration, or a speech-to-speech API. There is no third-party "app" route into Google's assistant like the old Actions.

## Multimodal chatbots

> [!note] Standard definition
> **Multimodal model:** "A model whose inputs, outputs, or both include more than one modality." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#multimodal-model))

> [!success] In simple words
> A bot that uses more than one *kind* of input or output: speaking while showing a screen, or answering a question about a photo.

```mermaid
flowchart LR
  V[Voice]:::key --> F[Fusion: combine inputs]
  T[Text]:::key --> F
  I[Image or camera]:::key --> F
  S[Sensors: location, touch]:::key --> F
  F --> R[Reasoning: multimodal LLM or separate models]
  R --> O1[Spoken reply]:::ok
  R --> O2[Screen: cards, images]:::ok
  R --> O3[Action: device control]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

| Pattern | Example |
|---|---|
| Speak in, screen out | Kiosk: say the order, see it on screen, tap to confirm |
| Image + question | Photo of a receipt: "Why was I charged twice?" |
| Start on one device, finish on another | Order by voice on the speaker, pay on the phone |
| Voice + location | "Is my dosa ready?" answered differently at the counter and in class |

| Model | What it does |
|---|---|
| CLIP (OpenAI, 2021) | Matches images and text in one embedding space: search photos by description |
| BLIP and similar | Image captioning and visual question answering |
| Multimodal LLMs | One model takes text and images, and some also take audio |

**Uses:** smart homes, cars (hands-free), healthcare (voice notes for doctors), retail (photo search), accessibility (describing images to blind users, voice for users who can't type).

## Security, privacy and accessibility

> [!danger] Voice-specific risks
> - **Always-listening devices:** process the wake word on the device and send audio only after it; make the listening state visible.
> - **Voice cloning:** AI tools can imitate a voice from recordings. Never use voice alone to authorize payments.
> - **Recordings are personal data:** they carry identity, health hints and background conversations. Get consent, keep them for the shortest time possible, and follow India's DPDP Act 2023.
> - **Commands from anyone nearby:** a TV, a video or another person can trigger the assistant. Require confirmation for sensitive actions.

> [!question] Did you know?
> For people with visual impairments or limited literacy, voice is often the *only* usable interface. Accessibility is a main reason to build voice, not an extra.

## Measuring a voice or multimodal bot

| Metric | Measures |
|---|---|
| WER | ASR accuracy |
| Intent accuracy | NLU on transcribed text |
| Task completion rate | Did the user finish the order? |
| End-to-end latency | From end of speech to start of reply |
| MOS | How natural the TTS voice sounds |
| Fallback / reprompt rate | How often the bot had to ask again |

## Sources

- Wikipedia: [Voice user interface](https://en.wikipedia.org/wiki/Voice_user_interface), [Speech recognition](https://en.wikipedia.org/wiki/Speech_recognition), [Keyword spotting](https://en.wikipedia.org/wiki/Keyword_spotting), [Word error rate](https://en.wikipedia.org/wiki/Word_error_rate), [Speech synthesis](https://en.wikipedia.org/wiki/Speech_synthesis), [Mean opinion score](https://en.wikipedia.org/wiki/Mean_opinion_score), [Google Assistant](https://en.wikipedia.org/wiki/Google_Assistant), [Cortana](https://en.wikipedia.org/wiki/Cortana_(virtual_assistant))
- [Google ML Glossary: multimodal model](https://developers.google.com/machine-learning/glossary#multimodal-model), [W3C: SSML 1.1](https://www.w3.org/TR/speech-synthesis11/)
- [Google: Conversational Actions sunset](https://developers.google.com/assistant/ca-sunset), [OpenAI: Deprecations](https://platform.openai.com/docs/deprecations)
- GitHub: [openai/whisper](https://github.com/openai/whisper), [mozilla/DeepSpeech](https://github.com/mozilla/DeepSpeech), [mozilla/TTS](https://github.com/mozilla/TTS), [coqui-ai/TTS](https://github.com/coqui-ai/TTS), [kaldi-asr/kaldi](https://github.com/kaldi-asr/kaldi)
- Code output: jiwer 4.0.0, run locally on 2026-12-11
