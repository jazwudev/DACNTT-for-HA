require('dotenv').config();
const axios = require('axios');
const _ = require('lodash');
const sentiment = require('sentiment');
const translate = require('translate-google');
const langdetect = require('langdetect');
const { multilingualLearningCompanionPrompt } = require('./multilingual-learning-prompt');
class ChatbotController {
    static detectLanguage(text) {
        try {
            const detectedLang = langdetect.detect(text)[0];
            const languageMap = {
                'en': 'en', 'vi': 'vi', 'ja': 'ja',
                'zh-cn': 'zh', 'ko': 'ko', 'fr': 'fr',
                'es': 'es', 'de': 'de', 'it': 'it', 'ru': 'ru'
            };
            return languageMap[detectedLang] || 'en';
        } catch (error) {
            console.error('Language detection error:', error);
            return 'en';
        }
    }
    

    static async translateText(text, targetLanguage = 'en') {
        try {
            if (!text || typeof text !== 'string' || text.trim() === '') {
                return text;
            }

            const translation = await translate(text, { to: targetLanguage });
            return translation || text;
        } catch (error) {
            console.error('Translation error:', error);
            return text;
        }
    }

    static limitConversationHistory(conversationHistory, maxLength = 10) {
        return conversationHistory.slice(-maxLength);
    }

    static analyzeConversationContext(conversationHistory) {
        const keywordWeights = {};

        conversationHistory.forEach(entry => {
            entry.content.toLowerCase().split(/\s+/)
                .filter(word => word.length > 3)
                .forEach(keyword => {
                    keywordWeights[keyword] = (keywordWeights[keyword] || 0) + 1;
                });
        });

        const topTopics = Object.entries(keywordWeights)
            .sort((a, b) => b[1] - a[1])
            .slice(0, 3)
            .map(([topic]) => topic);

        return { dominantTopics: topTopics, conversationLength: conversationHistory.length };
    }

    static async ChatBot(req, res) {
        try {
            const { message, conversationHistory = [], preferredLanguage } = req.body;

            if (!message || message.trim() === '') {
                return res.status(400).json({ error: 'Message cannot be empty' });
            }

            // Detect the language of the incoming message
            const detectedLanguage = ChatbotController.detectLanguage(message);

            // Use preferred language if specified, otherwise use detected language
            const targetLanguage = preferredLanguage || detectedLanguage;

            const sentimentResult = sentiment(message);
            const sentimentScore = sentimentResult && typeof sentimentResult.score === 'number'
                ? sentimentResult.score
                : 0;

            const grammarAndSpellingResult = await ChatbotController.checkGrammarAndSpelling(message, targetLanguage);
            const correctedMessage = grammarAndSpellingResult.correctedMessage;

            const translatedMessage = await ChatbotController.translateText(correctedMessage, 'en');

            const updatedHistory = [
                ...conversationHistory,
                { role: 'user', content: translatedMessage, sentiment: sentimentScore, language: targetLanguage }
            ];

            const selectedModel = ChatbotController.selectAppropriateModel(translatedMessage, updatedHistory);

            const response = await ChatbotController.queryHuggingFaceAPI(translatedMessage, selectedModel, updatedHistory, targetLanguage);

            const enhancedResponse = await ChatbotController.enhanceResponseWithKnowledge(response, translatedMessage);

            const finalResponse = ChatbotController.enhanceResponseForLearning(
                enhancedResponse,
                message,
                {
                    correctedMessage,
                    learningFeedback: grammarAndSpellingResult.learningFeedback
                },
                sentimentScore,
                targetLanguage
            );
            console.log(`Dữ liệu trả về: ${response}`)
            const localizedResponse = await ChatbotController.translateText(finalResponse, targetLanguage);

            ChatbotController.streamResponse(res, localizedResponse);
        } catch (error) {
            console.error('Error in ChatBot:', error);
            res.status(500).json({ error: 'An error occurred while processing your request.' });
        }
    }

    static async checkGrammarAndSpelling(text, language = 'en') {
        try {
            const response = await axios.post(
                'https://api.languagetool.org/v2/check',
                new URLSearchParams({ text, language }),
                { headers: { 'Content-Type': 'application/x-www-form-urlencoded' } }
            );

            let correctedMessage = text;
            const learningFeedback = [];

            if (response.data?.matches?.length > 0) {
                response.data.matches.forEach(match => {
                    if (match.replacements?.length > 0) {
                        correctedMessage = correctedMessage.substring(0, match.offset) +
                            match.replacements[0].value +
                            correctedMessage.substring(match.offset + match.length);
                    }
                    learningFeedback.push({
                        type: 'grammar',
                        rule: match.rule.description,
                        explanation: match.message,
                        context: match.context.text
                    });
                });
            }

            return { correctedMessage, learningFeedback };
        } catch (error) {
            console.error('Grammar check error:', error);
            return { correctedMessage: text, learningFeedback: [] };
        }
    }
    
    static async testHuggingFaceConnection() {
        try {
            const response = await axios.post(
                'https://api-inference.huggingface.co/models/gpt2',
                { inputs: "Hello, how are you?" },
                {
                    headers: {
                        'Authorization': `Bearer ${process.env.HUGGING_FACE_API_KEY}`,
                        'Content-Type': 'application/json'
                    },
                    timeout: 10000
                }
            );
            return response.status === 200;
        } catch (error) {
            console.error('Hugging Face Connection Test Failed:', error);
            return false;
        }
    }

    static selectAppropriateModel(message, conversationHistory, contextAnalysis = {}) {
        const models = [
            'EleutherAI/gpt-neo-1.3B',
            'EleutherAI/gpt-j-6B',
            'mistralai/Mistral-7B-v0.1',
            'meta-llama/Llama-2-7b-chat-hf',
            'tiiuae/falcon-7b-instruct'
        ];
    
        const modelSelectors = [
            { keywords: ['code', 'programming'], model: 'microsoft/CodeGPT-small-py' },
            { keywords: ['story', 'creative'], model: 'mistralai/Mistral-7B-v0.1' },
            { keywords: ['chat', 'conversation'], model: 'meta-llama/Llama-2-7b-chat-hf' },
            { keywords: ['fact', 'knowledge'], model: 'tiiuae/falcon-7b-instruct' }
        ];
    
        if (contextAnalysis.dominantTopics) {
            const contextModel = modelSelectors.find(selector =>
                contextAnalysis.dominantTopics.some(topic => selector.keywords.includes(topic))
            );
            if (contextModel) return contextModel.model;
        }
    
        const selectedModel = _.find(modelSelectors, selector =>
            _.some(selector.keywords, keyword => message.toLowerCase().includes(keyword))
        );
    
        return selectedModel ? selectedModel.model : models[_.random(models.length - 1)];
    }

    static async queryHuggingFaceAPI(message, model, conversationHistory, targetLanguage = 'en') {
        const apiEndpoint = 'https://api-inference.huggingface.co/models/';
    
        if (!process.env.HUGGING_FACE_API_KEY) {
            throw new Error('Hugging Face API Key is missing');
        }
    
        const conversationContext = conversationHistory
            .map(entry => `${entry.role}: ${entry.content}`)
            .join('\n');
    
        const fullPrompt = conversationContext
            ? `Context:\n${conversationContext}\n\nUser: ${message}\nAI:`
            : message;
    
        const advancedEnglishAssistance = multilingualLearningCompanionPrompt(targetLanguage);
    
        const combinedPrompt = `${advancedEnglishAssistance}\n\n${fullPrompt}`;
    
        try {
            const response = await axios.post(
                `${apiEndpoint}${model}`,
                {
                    inputs: combinedPrompt,
                    parameters: {
                        max_new_tokens: 200,
                        temperature: 0.7,
                        top_p: 0.9,
                        top_k: 40,
                        repetition_penalty: 1.1
                    }
                },
                {
                    headers: {
                        'Authorization': `Bearer ${process.env.HUGGING_FACE_API_KEY}`,
                        'Content-Type': 'application/json; charset=UTF-8'
                    },
                    timeout: 15000
                }
            );
    
            if (!response.data?.[0]?.generated_text) {
                throw new Error('Invalid response from Hugging Face API');
            }
    
            let generatedText = response.data[0].generated_text
                .replace(combinedPrompt, '')
                .trim()
                .replace(/[^\w\s.,?!]/g, '');
    
            const unwantedPhrases = [
                "I'm sorry, but", "I couldn't generate a response", "Please try again",
                "As an AI", "I cannot", "I do not"
            ];
    
            unwantedPhrases.forEach(phrase => {
                generatedText = generatedText.replace(new RegExp(phrase, 'gi'), '').trim();
            });
    
            const sentences = generatedText.split('.');
            generatedText = sentences[0].trim() + (sentences.length > 1 ? '.' : '');
    
            return await ChatbotController.translateText(generatedText, targetLanguage) || "I'm here to help. What would you like to know?";
        } catch (error) {
            console.error('Error querying Hugging Face API:', error.response?.data || error.message);
            return "I'm here to help. What would you like to know?";
        }
    }

    static async enhanceResponseWithKnowledge(response, message) {
        try {
            const normalizedMessage = message.trim().replace(/ /g, '_');
            const wikipediaUrl = `https://en.wikipedia.org/api/rest_v1/page/summary/${encodeURIComponent(normalizedMessage)}`;
    
            const wikipediaResponse = await axios.get(wikipediaUrl, {
                validateStatus: (status) => status === 200 || status === 404
            });
    
            if (wikipediaResponse.status === 200 && wikipediaResponse.data && wikipediaResponse.data.extract) {
                return `${response}\n\nDid you know?\n${wikipediaResponse.data.extract}`;
            }
        } catch (error) {
            console.error('Error querying Wikipedia:', error);
        }
    
        return response;
    }

    static localizeExercise(exercise, targetLanguage) {
        const localizations = {
            'en': exercise,
            'vi': this.translateExerciseToVietnamese(exercise),
            'ja': this.translateExerciseToJapanese(exercise),
            'zh': this.translateExerciseToMandarin(exercise),
            // Thêm các ngôn ngữ khác
        };
    
        return localizations[targetLanguage] || exercise;
    }

    static generateVocabularyExercise(message) {
        const wordTypes = ['nouns', 'verbs', 'adjectives', 'phrasal verbs'];
        const selectedType = wordTypes[Math.floor(Math.random() * wordTypes.length)];
    
        return {
            type: 'vocabulary',
            wordType: selectedType,
            explanation: `Let's explore some interesting ${selectedType}!`,
            words: this.extractRelevantWords(message, selectedType),
            exercise: this.createVocabularyChallengeFromWords()
        };
    }

    static generatePronunciationExercise(message) {
        const pronunciationFocus = [
            'silent letters',
            'word stress',
            'vowel sounds',
            'consonant clusters'
        ];
    
        const selectedFocus = pronunciationFocus[Math.floor(Math.random() * pronunciationFocus.length)];
    
        return {
            type: 'pronunciation',
            focus: selectedFocus,
            explanation: `Let's improve your ${selectedFocus} skills!`,
            example: this.generatePronunciationExample(selectedFocus),
            exercise: this.createPronunciationChallenge(selectedFocus)
        };
    }
    

    static selectLearningExerciseType() {
        const exerciseTypes = ['grammar', 'vocabulary', 'pronunciation'];
        return exerciseTypes[Math.floor(Math.random() * exerciseTypes.length)];
    }

    static enhanceResponseForLearning(response, originalMessage, englishLearningResult, sentimentScore, targetLanguage) {
        let cleanedResponse = this.cleanResponse(response);
    
        let result = cleanedResponse;
    
        result = this.addGrammarCorrection(result, originalMessage, englishLearningResult);
    
        result = this.addSentimentResponse(result, sentimentScore, targetLanguage);
    
        return result.trim();
    }

    static addSentimentResponse(response, sentimentScore, targetLanguage = 'en') {
        let sentimentMessage = '';
        if (sentimentScore < -2) {
            sentimentMessage = {
                'en': 'I sense you might be feeling down. Would you like to talk about it?',
                'vi': 'Tôi cảm thấy bạn có thể đang buồn. Bạn có muốn nói về điều đó không?',
                'ja': 'あなたが落ち込んでいるように感じます。それについて話したいですか？',
                'zh': '我感觉你可能心情不好。你想谈谈吗？',
                'ko': '기분이 안 좋아 보이네요. 이야기하고 싶으세요?'
            }[targetLanguage] || 'I sense you might be feeling down. Would you like to talk about it?';
        } else if (sentimentScore > 2) {
            sentimentMessage = {
                'en': 'Wow, you seem to be in a great mood today!',
                'vi': 'Wow, hôm nay bạn có vẻ rất vui!',
                'ja': 'わあ、今日はとても良い気分のようですね！',
                'zh': '哇，你今天看起来心情很好！',
                'ko': '와, 오늘 기분이 좋아 보이네요!'
            }[targetLanguage] || 'Wow, you seem to be in a great mood today!';
        }

        return sentimentMessage ? `${response}\n\n${sentimentMessage}` : response;
    }

    static addGrammarCorrection(response, originalMessage, englishLearningResult) {
        if (englishLearningResult.correctedMessage !== originalMessage) {
            response += `\n\nI noticed a small improvement for your sentence:\n"${englishLearningResult.correctedMessage}"`;

            if (englishLearningResult.learningFeedback?.length > 0) {
                response += '\n\nQuick English tip:';
                englishLearningResult.learningFeedback.slice(0, 2).forEach(feedback => {
                    response += `\n- ${feedback.rule}: ${feedback.explanation}`;
                });
            }
        }

        return response;
    }

    static cleanResponse(response) {
        let cleaned = response.replace(/[^\w\s.,?!-]/g, '');

        const unwantedPhrases = [
            'I\'m an AI', 'As an AI language model', 'I cannot', 'I do not', 'I\'m sorry', 'Please note'
        ];

        unwantedPhrases.forEach(phrase => {
            cleaned = cleaned.replace(new RegExp(phrase, 'gi'), '');
        });

        return cleaned.substring(0, 300).trim();
    }

    static streamResponse(res, text) {
        const cleanText = text.replace(/[^\w\s.,?!-]/g, '').trim();

        const words = cleanText.split(/\s+/);

        words.forEach((word, index) => {
            setTimeout(() => {
                const payload = {
                    word: index > 0 ? ` ${word}` : word,
                    isLast: index === words.length - 1
                };

                res.write(`data: ${JSON.stringify(payload)}\n\n`);

                if (payload.isLast) {
                    res.end();
                }
            }, (index + 1) * 100);
        });
    }
}

module.exports = ChatbotController;