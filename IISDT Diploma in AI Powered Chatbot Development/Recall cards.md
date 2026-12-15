---
tags:
  - meta/cards
---

# Recall cards: Diploma in AI Powered Chatbot Development

#flashcards/iisdt-ai-chatbot

## [[Introduction to AI and Chatbot Technology]]

Define artificial intelligence (Google ML Glossary)::A non-human program or model that can solve sophisticated tasks.
Define machine learning (Google ML Glossary)::A program or system that trains a model from input data.
Narrow AI vs general AI?::Narrow AI is good at one task and exists today (every chatbot). General AI could do any intellectual task a human can and is still hypothetical.
Rule-based vs AI-powered vs hybrid chatbot?::Rule-based follows fixed rules and buttons. AI-powered understands free text with ML and NLP. Hybrid uses rules for critical flows and AI for the rest.
Name the parts of an AI chatbot in order::NLU (intent and entities), dialogue manager, backend integration, response generation.
Define natural language understanding (Google ML Glossary)::A subset of natural language processing that determines the intentions of something said or typed.
Define large language model (Google ML Glossary)::At a minimum, a language model having a very high number of parameters. More informally, any Transformer-based language model, such as Gemini or GPT.
Define hallucination (Google ML Glossary)::The production of plausible-seeming but factually incorrect output by a generative AI model that purports to be making an assertion about the real world.
Define RAG (Google ML Glossary)::A technique for improving the quality of large language model output by grounding it with sources of knowledge retrieved after the model was trained.
Resolution rate vs fallback rate?::Resolution rate is the share of issues solved without a human. Fallback rate is the share of messages the bot didn't understand.
What replaced Microsoft Bot Framework?::The Microsoft 365 Agents SDK. Bot Framework's long-term support ended in December 2025.

## [[Fundamentals of Natural Language Processing (NLP)]]

Define natural language processing (Google ML Glossary)::The field of teaching computers to process what a user said or typed using linguistic rules. Almost all modern natural language processing relies on machine learning.
Define tokenizer (Google ML Glossary)::A system or algorithm that translates a sequence of input data into tokens.
Why do modern models use subword tokenization?::Rare and unseen words split into known pieces, so no word is out-of-vocabulary.
Stemming vs lemmatization?::Stemming chops endings by rule and may give non-words (studies to studi). Lemmatization uses a dictionary and the part of speech to give the real base form (studies to study).
Why is removing stop words risky for sentiment?::Negations like "not" are on the stop list, so "not good" becomes "good".
Define bag of words (Google ML Glossary)::A representation of the words in a phrase or passage, irrespective of order.
What does TF-IDF reward?::Words frequent in this document but rare across the whole collection.
Word2Vec vs BERT embeddings?::Word2Vec gives one fixed vector per word. BERT gives a different vector for each use of a word, depending on the sentence.
What does BIO tagging mean?::B begins an entity, I continues it, O is outside any entity. One tag per token.
Intent vs slot?::The intent is what the user wants to do (place_order). Slots are the details it needs (item, quantity, time).
BERT vs GPT?::BERT is encoder-only, reads both directions, and is best at understanding tasks. GPT is decoder-only, predicts the next token, and is best at generating.
Define attention (Google ML Glossary)::A mechanism used in a neural network that indicates the importance of a particular word or part of a word.
What replaced Microsoft LUIS?::Conversational language understanding (CLU) in Azure AI Language. LUIS was retired on 31 March 2026.

## [[Machine Learning and AI for Chatbots]]

Define supervised machine learning (Google ML Glossary)::Training a model from features and their corresponding labels.
Define unsupervised machine learning (Google ML Glossary)::Training a model to find patterns in a dataset, typically an unlabeled dataset.
How does unsupervised learning help a chatbot?::Clustering unhandled chat logs reveals new intents, which are then labelled and added.
Training vs validation vs test set?::Train on the training set, tune on the validation set, and check the test set once at the end.
Define overfitting (Google ML Glossary)::Creating a model that matches the training data so closely that the model fails to make correct predictions on new data.
Precision vs recall in plain words?::Precision: when the bot predicts an intent, how often it is right (false alarms). Recall: of all real cases, how many it caught (misses).
Why is accuracy misleading on imbalanced data?::A model that always predicts the majority class scores high accuracy while missing every rare class.
RNN vs LSTM vs Transformer?::An RNN reads one token at a time and forgets long context. An LSTM adds gates to remember longer. A Transformer reads all tokens in parallel with attention.
Define policy in RL (Google ML Glossary)::In reinforcement learning, an agent's probabilistic mapping from states to actions.
The three steps of RLHF?::Fine-tune on human-written answers, train a reward model on human rankings, then optimise the LLM against the reward model (PPO).
Define LoRA (Google ML Glossary)::A parameter-efficient technique for fine tuning that freezes the model's pre-trained weights and then inserts a small set of trainable weights into the model.
Prompting vs RAG vs fine-tuning: when to use which?::Prompting for behaviour and format. RAG for facts that change. Fine-tuning for a fixed task at high volume, or a style prompting can't reach.
Why split before augmenting data?::Paraphrases of one message in both the training and test sets inflate the test score.
Define temperature (Google ML Glossary)::A hyperparameter that controls the degree of randomness of a model's output.
What replaced OpenAI Gym, and how does the API differ?::Gymnasium (import gymnasium as gym). reset() returns (observation, info), and step() returns five values with terminated and truncated.

## [[Chatbot Frameworks and Platforms]]

Platform vs channel?::A platform provides NLU, dialogue management and integrations (Dialogflow, Rasa). A channel is where users chat (WhatsApp, Telegram, a website).
Define Dialogflow (Google Cloud)::A natural language understanding platform that makes it easy to design and integrate a conversational user interface into your mobile app, web application, device, bot, interactive voice response system, and so on.
What is fulfillment in Dialogflow?::When fulfillment is enabled for an intent, Dialogflow responds by calling a service you define (a webhook), for example to check a database.
Dialogflow ES vs CX?::ES uses intents and contexts and suits small to medium bots. CX uses flows and pages (a visual state machine) for large bots; it is now called Conversational Agents.
What replaced the Microsoft Bot Framework SDK, LUIS and QnA Maker?::The Microsoft 365 Agents SDK, plus conversational language understanding (CLU) and question answering in Azure AI Language.
What replaced IBM Watson Assistant?::IBM watsonx Orchestrate.
Name the main Rasa files and their jobs::nlu.yml (training phrases), domain.yml (intents, slots, responses), rules.yml (fixed paths), stories.yml (example conversations), actions.py (custom Python actions), config.yml (pipeline and policies).
What is a Rasa form?::A loop that asks for each required slot in turn before running an action.
Define Amazon Lex V2 (AWS)::An AWS service for building conversational interfaces for applications using voice and text.
WhatsApp customer service window?::Free-form replies are allowed only within 24 hours of the user's last message. Outside it, only pre-approved template messages.
How does Meta charge for WhatsApp messages since July 2025?::Per message, by category and market, and only for messages from businesses to users.
How do you check that a Meta webhook request is genuine?::Verify the X-Hub-Signature-256 header (a SHA-256 signature of the payload made with your app secret) before trusting the body.
Which Messenger message tags stopped working on Apr 27, 2026?::CONFIRMED_EVENT_UPDATE, ACCOUNT_UPDATE and POST_PURCHASE_UPDATE now return error code 100. Order and account updates go through pre-approved Utility Messages templates.

## [[Programming for Chatbot Development]]

Rule-based vs retrieval vs generative replies?::Rule-based uses if/regex rules. Retrieval (ChatterBot, fuzzy match) returns the closest stored reply. Generative (LLM) writes a new reply.
Why set score_cutoff in fuzzy matching?::Without it, any input gets some match ("pizza" matched "pav bhaji" at 51). With a cutoff it returns None and the bot can ask again.
What replaced fuzzywuzzy?::thefuzz (from thefuzz import process). Same API, same maintainers.
What replaced openai.ChatCompletion.create?::client = OpenAI(), then client.responses.create(...) or client.chat.completions.create(...). The old call raises APIRemovedInV1 in openai 1.0 and later.
Where should an API key live?::In an environment variable or a git-ignored .env file, never in source code.
Why never deploy Flask with debug=True?::The debugger allows executing arbitrary Python code from the browser.
Define API (MDN)::A set of features and rules that exist inside a software program (the application) enabling interaction with it through software - as opposed to a human user interface.
API vs webhook?::With an API, your bot calls another system. With a webhook, the other system calls your bot when an event happens.
What does HTTP 429 mean and how do you handle it?::Too Many Requests (rate limited). Retry with exponential backoff and cache answers.
Short-term vs long-term chatbot memory?::Short-term holds this conversation (recent turns, slots being filled). Long-term holds the user's profile across sessions, in a database.
Why not send the whole chat history to an LLM every turn?::Cost and latency grow every turn, and it eventually overflows the context window. Keep the last N turns plus a summary.
Define SQL injection (OWASP)::A SQL injection attack consists of insertion or injection of a SQL query via the input data from the client to the application.
What replaced Microsoft Power Virtual Agents?::Microsoft Copilot Studio.

## [[Voice and Multimodal Chatbots]]

Name the stages of a voice bot pipeline in order::Wake word, ASR (speech to text), NLU, dialogue manager and backend, reply text, TTS (text to speech).
Define voice user interface (Wikipedia)::Enables spoken human interaction with computers, using speech recognition to understand spoken commands and answer questions, and typically text to speech to play a reply.
Why use a separate wake-word model?::A small always-on model listens only for the wake word, so the large ASR model (and any upload) runs only after it.
How is word error rate calculated?::(Substitutions + deletions + insertions) divided by the number of words actually said. Lower is better.
Why normalize text before computing WER?::Otherwise formatting differences such as "1" vs "one" count as errors.
What is MOS?::Mean opinion score: listeners rate samples on a fixed scale (usually 1 to 5) and MOS is the average. Used for TTS quality.
What is SSML for?::An XML markup language that controls how TTS speaks: pauses, how numbers and dates are read, emphasis.
What replaced Mozilla DeepSpeech?::OpenAI Whisper (open source) or a cloud speech-to-text API. DeepSpeech is archived.
What happened to Google Conversational Actions (Actions SDK)?::Google shut them down on 13 June 2023.
Define multimodal model (Google ML Glossary)::A model whose inputs, outputs, or both include more than one modality.
Give three voice UX rules::Keep replies short, offer at most three choices, and confirm before acting on anything important (allow barge-in too).
Why never use voice alone to authorize payments?::AI tools can clone voices, and anyone nearby (or a TV) can speak to the device.
