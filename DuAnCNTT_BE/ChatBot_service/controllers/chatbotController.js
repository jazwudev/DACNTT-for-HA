require('dotenv').config();
const axios = require('axios');
const _ = require('lodash');
const sentiment = require('sentiment');
const translate = require('translate-google');

class ChatbotController {
    static async ChatBot(req, res) {
        try {
            const { message, conversationHistory = [], language = 'en' } = req.body;

            if (!message || message.trim() === '') {
                return res.status(400).json({ error: 'Message cannot be empty' });
            }

            const sentimentResult = sentiment(message);
            const sentimentScore = sentimentResult && typeof sentimentResult.score === 'number'
                ? sentimentResult.score
                : 0;

            const grammarAndSpellingResult = await ChatbotController.checkGrammarAndSpelling(message, language);
            const correctedMessage = grammarAndSpellingResult.correctedMessage;

            const translatedMessage = await ChatbotController.translateText(correctedMessage, language);

            const updatedHistory = [
                ...conversationHistory,
                { role: 'user', content: translatedMessage, sentiment: sentimentScore }
            ];

            const selectedModel = ChatbotController.selectAppropriateModel(translatedMessage, updatedHistory);

            const response = await ChatbotController.queryHuggingFaceAPI(translatedMessage, selectedModel, updatedHistory);

            const enhancedResponse = await ChatbotController.enhanceResponseWithKnowledge(response, translatedMessage);

            const finalResponse = ChatbotController.enhanceResponseForLearning(
                enhancedResponse,
                message,
                {
                    correctedMessage,
                    learningFeedback: grammarAndSpellingResult.learningFeedback
                },
                sentimentScore
            );

            ChatbotController.streamResponse(res, finalResponse);
        } catch (error) {
            console.error('Error in ChatBot:', error);
            res.status(500).json({ error: 'An error occurred while processing your request.' });
        }
    }

    static async checkGrammarAndSpelling(text, language = 'en') {
        try {
            const response = await axios.post('https://api.languagetool.org/v2/check', 
                new URLSearchParams({
                    text: text,
                    language: language
                }),
                {
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
                    }
                }
            );
    
            let correctedMessage = text;
            const learningFeedback = [];
    
            if (response.data && response.data.matches && response.data.matches.length > 0) {
                response.data.matches.forEach(match => {
                    if (match.replacements && match.replacements.length > 0) {
                        correctedMessage = correctedMessage.substring(0, match.offset) + 
                            match.replacements[0].value + 
                            correctedMessage.substring(match.offset + match.length);
                    }
    
                    learningFeedback.push({
                        type: 'grammar',
                        rule: match.rule.description,
                        explanation: match.message,
                        example: match.context.text
                    });
                });
            }
    
            return {
                correctedMessage,
                learningFeedback
            };
        } catch (error) {
            console.error('Error checking grammar and spelling:', error.response ? error.response.data : error.message);
            return {
                correctedMessage: text,
                learningFeedback: []
            };
        }
    }

    static async translateText(text, targetLanguage = 'en') {
        try {
            const translation = await translate(text, { to: targetLanguage });
            return translation;
        } catch (error) {
            console.error('Error translating text:', error);
            return text;
        }
    }

    static selectAppropriateModel(message, conversationHistory) {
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

        const selectedModel = _.find(modelSelectors, selector =>
            _.some(selector.keywords, keyword => message.toLowerCase().includes(keyword))
        );

        return selectedModel ? selectedModel.model : models[_.random(models.length - 1)];
    }

    static async queryHuggingFaceAPI(message, model, conversationHistory) {
        const safeConversationHistory = Array.isArray(conversationHistory)
            ? conversationHistory
            : [];
    
        const apiEndpoint = 'https://api-inference.huggingface.co/models/';
    
        if (!process.env.HUGGING_FACE_API_KEY) {
            throw new Error('Hugging Face API Key is missing');
        }
    
        const conversationContext = safeConversationHistory
            .map(entry => `${entry.role}: ${entry.content}`)
            .join('\n');
    
        const fullPrompt = conversationContext
            ? `Context:\n${conversationContext}\n\nUser: ${message}\nAI:`
            : message;
    
        try {
            const response = await axios.post(
                `${apiEndpoint}${model}`,
                {
                    inputs: fullPrompt,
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
    
            if (!response.data || !response.data[0] || !response.data[0].generated_text) {
                throw new Error('Invalid response from Hugging Face API');
            }

            let generatedText = response.data[0].generated_text;

            generatedText = generatedText.replace(fullPrompt, '').trim();

            const unwantedPhrases = [
                "I'm sorry, but",
                "I couldn't generate a response",
                "Please try again",
                "As an AI",
                "I cannot",
                "I do not"
            ];
    
            unwantedPhrases.forEach(phrase => {
                generatedText = generatedText.replace(new RegExp(phrase, 'gi'), '').trim();
            });

            const sentences = generatedText.split('.');
            generatedText = sentences[0].trim() + (sentences.length > 1 ? '.' : '');

            generatedText = generatedText.replace(/[^\w\s.,?!]/g, '').trim();

            return generatedText || "I'm here to help. What would you like to know?";
    
        } catch (error) {
            console.error('Error querying Hugging Face API:', error);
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

    static enhanceResponseForLearning(response, originalMessage, englishLearningResult, sentimentScore) {
        let cleanedResponse = this.cleanResponse(response);

        let result = cleanedResponse;

        result = this.addGrammarCorrection(result, originalMessage, englishLearningResult);

        result = this.addSentimentResponse(result, sentimentScore);
    
        return result.trim();
    }

    static addSentimentResponse(response, sentimentScore) {
        if (sentimentScore < -2) {
            response += '\n\nI sense you might be feeling down. Would you like to talk about it?';
        } else if (sentimentScore > 2) {
            response += '\n\nWow, you seem to be in a great mood today!';
        }
    
        return response;
    }

    static addGrammarCorrection(response, originalMessage, englishLearningResult) {
        if (englishLearningResult.correctedMessage !== originalMessage) {
            response += `\n\nI noticed a small improvement for your sentence:\n"${englishLearningResult.correctedMessage}"`;

            if (englishLearningResult.learningFeedback && englishLearningResult.learningFeedback.length > 0) {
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
            'I\'m an AI',
            'As an AI language model',
            'I cannot',
            'I do not',
            'I\'m sorry',
            'Please note'
        ];
    
        unwantedPhrases.forEach(phrase => {
            cleaned = cleaned.replace(new RegExp(phrase, 'gi'), '');
        });

        cleaned = cleaned.substring(0, 300);
    
        return cleaned.trim();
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