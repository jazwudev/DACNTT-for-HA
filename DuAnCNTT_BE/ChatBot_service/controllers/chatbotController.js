require('dotenv').config();
const axios = require('axios');
const cors = require('cors');
const _ = require('lodash');
const nlp = require('compromise');

class ChatbotController {
    static async ChatBot(req, res) {
        try {
            const { message } = req.body;
    
            if (!message || message.trim() === '') {
                return res.status(400).json({ error: 'Message cannot be empty' });
            }
            
            ChatbotController.setCORSHeaders(res); // Sử dụng tên lớp thay vì this
    
            if (req.method === 'OPTIONS') {
                return res.status(200).end();
            }
    
            ChatbotController.setSSEHeaders(res); // Sử dụng tên lớp thay vì this
    
            const selectedModel = ChatbotController.selectAppropriateModel(message); // Sử dụng tên lớp thay vì this
            const response = await ChatbotController.queryHuggingFaceAPI(message, selectedModel); // Sử dụng tên lớp thay vì this
            ChatbotController.streamResponse(res, response); // Sử dụng tên lớp thay vì this
    
        } catch (error) {
            ChatbotController.handleError(res, error); // Sử dụng tên lớp thay vì this
        }
    }

    static setCORSHeaders(res) {
        res.setHeader('Access-Control-Allow-Origin', '*');
        res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
        res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
    }

    static setSSEHeaders(res) {
        res.setHeader('Content-Type', 'text/event-stream');
        res.setHeader('Cache-Control', 'no-cache');
        res.setHeader('Connection', 'keep-alive');
    }

    static streamResponse(res, text) {
        // Kiểm tra nếu text là JSON thì parse
        let content = typeof text === 'string' ? text : JSON.parse(text);
        
        // Nếu là đối tượng JSON, lấy correctedResponse
        const responseText = typeof content === 'object' 
            ? content.correctedResponse || JSON.stringify(content) 
            : content;

        const words = responseText.split(/\s+/);
      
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

    static selectAppropriateModel(message) {
        const models = [
            'EleutherAI/gpt-neo-1.3B',
            'EleutherAI/gpt-j-6B',
            'mistralai/Mistral-7B-v0.1',
            'meta-llama/Llama-2-7b-chat-hf',
            'tiiuae/falcon-7b-instruct' 
        ];
    
        const modelSelectors = [
            { 
                keywords: ['code', 'programming'], 
                model: 'microsoft/CodeGPT-small-py' 
            },
            { 
                keywords: ['story', 'creative'], 
                model: 'mistralai/Mistral-7B-v0.1' 
            },
            { 
                keywords: ['chat', 'conversation'], 
                model: 'meta-llama/Llama-2-7b-chat-hf' 
            }
        ];
    
        const selectedModel = _.find(modelSelectors, selector => 
            _.some(selector.keywords, keyword => 
                message.toLowerCase().includes(keyword)
            )
        );
    
        return selectedModel ? selectedModel.model : models[_.random(models.length - 1)];
    }

    static addEnglishLearningPrompt(message) {
        const doc = nlp(message);
        let correctedMessage = message;
        let learningFeedback = [];

        // 1. Kiểm tra và sửa lỗi viết hoa
        if (!/^[A-Z]/.test(correctedMessage)) {
            correctedMessage = correctedMessage.charAt(0).toUpperCase() + correctedMessage.slice(1);
            learningFeedback.push({
                type: 'grammar',
                rule: 'Capitalize the first letter of a sentence',
                explanation: 'In English, always start a sentence with a capital letter.'
            });
        }

        // 2. Kiểm tra và sửa lỗi kết thúc câu
        if (!/[.!?]$/.test(correctedMessage)) {
            correctedMessage += '.';
            learningFeedback.push({
                type: 'punctuation',
                rule: 'End sentences with punctuation',
                explanation: 'Every sentence should end with a period (.), question mark (?), or exclamation mark (!).'
            });
        }

        // 3. Kiểm tra thì tiếp diễn
        const tenses = doc.verbs().out('array');
        if (tenses.some(verb => verb.includes('ing'))) {
            const hasToBe = doc.has('is are am was were');
            if (!hasToBe) {
                correctedMessage = correctedMessage.replace(/(\bis\b|\bare\b|\bam\b|\bwas\b|\bwere\b)?\b(\w+ing)\b/g, (match, toBe, verb) => {
                    learningFeedback.push({
                        type: 'tense',
                        rule: 'Present Continuous Tense',
                        explanation: 'Use "to be" (is/are/am) + verb-ing to describe an action happening now.',
                        example: `Incorrect: I walking\nCorrect: I am walking`
                    });
                    return toBe ? match : `am ${verb}`;
                });
            }
        }

        // 4. Kiểm tra thì hoàn thành
        if (tenses.some(verb => verb.includes('ed'))) {
            const hasHave = doc.has('have has');
            if (!hasHave) {
                correctedMessage = correctedMessage.replace(/\b(\w+ed)\b/g, (match, verb) => {
                    learningFeedback.push({
                        type: 'tense',
                        rule: 'Past Simple Tense',
                        explanation: 'Use "have/has" + past participle for completed actions',
                        example: `Incorrect: I eat dinner\nCorrect: I have eaten dinner`
                    });
                    return `have ${verb}`;
                });
            }
        }

        // 5. Kiểm tra từ dễ nhầm lẫn
        const confusedWords = ['their', 'there', 'they\'re', 'to', 'too', 'two'];
        const words = doc.terms().out('array');
        words.forEach((word) => {
            if (confusedWords.includes(word.toLowerCase())) {
                learningFeedback.push({
                    type: 'vocabulary',
                    rule: 'Commonly Confused Words',
                    explanation: this.getConfusedWordExplanation(word.toLowerCase())
                });
            }
        });

        return {
            correctedMessage,
            learningFeedback
        };
    }

    static getConfusedWordExplanation(word) {
        const explanations = {
            'their': 'Possessive pronoun (belonging to them)',
            'there': 'Indicates location',
            'they\'re': 'Contraction of "they are"',
            'to': 'Preposition or part of infinitive',
            'too': 'Also or excessively',
            'two': 'The number 2'
        };
        return explanations[word] || 'No specific explanation available';
    }

    static async queryHuggingFaceAPI(message, model) {
        console.log('API Key:', process.env.HUGGING_FACE_API_KEY ? 'Present' : 'Missing');
        console.log('Selected Model:', model);
    
        const apiEndpoint = 'https://api-inference.huggingface.co/models/';
    
        // Kiểm tra và validate API key
        if (!process.env.HUGGING_FACE_API_KEY) {
            throw new Error('Hugging Face API Key is missing');
        }
    
        const models = [
            'microsoft/DialoGPT-medium', // Thêm model chat cụ thể 
            'EleutherAI/gpt-neo-1.3B',
            'EleutherAI/gpt-j-6B',
            'mistralai/Mistral-7B-v0.1'
        ];
    
        const timeout = (ms) => new Promise((_, reject) => 
            setTimeout(() => reject(new Error('Timeout')), ms)
        );
    
        const englishLearningResult = ChatbotController.addEnglishLearningPrompt(message);
    
        // Chỉ gửi câu hỏi gốc, không gửi prompt học tiếng Anh
        const enhancedMessage = englishLearningResult.correctedMessage;
    
        const apiCalls = models.map(async (currentModel) => {
            try {
                const fullUrl = `${apiEndpoint}${currentModel}`;
                console.log(`Attempting to call: ${fullUrl}`);
    
                const response = await Promise.race([
                    axios.post(
                        fullUrl, 
                        {
                            inputs: enhancedMessage, 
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
                                'Content-Type': 'application/json'
                            },
                            timeout: 15000 // Timeout 15 giây
                        }
                    ),
                    timeout(15000) 
                ]);
    
                console.log('Full Response:', JSON.stringify(response.data, null, 2));
    
                const processedResponse = ChatbotController.processResponse(response.data);
    
                console.log('Processed Response:', processedResponse);
    
                return processedResponse 
                    ? ChatbotController.enhanceResponseForLearning(processedResponse, message, englishLearningResult) 
                    : null;
            } catch (error) {
                console.error(`Error with model ${currentModel}:`, {
                    message: error.message,
                    response: error.response ? error.response.data : 'No response',
                    status: error.response ? error.response.status : 'N/A'
                });
                return null;
            }
        });
    
        try {
            const results = await Promise.all(apiCalls);
    
            console.log('API Call Results:', results);
    
            const validResponse = results.find(result => result !== null);
    
            if (!validResponse) {
                console.log('No valid response found, using fallback');
                return ChatbotController.fallbackResponse(message);
            }
    
            return validResponse;
        } catch (error) {
            console.error('Final error:', error);
            return ChatbotController.fallbackResponse(message);
        }
    }
    
    static buildLanguageLearningPrompt(originalMessage, correctedMessage) {
        return `You are an English tutor. Help the user improve their English by responding in a way that teaches grammar and vocabulary. Here is the user's message: "${correctedMessage}". Please provide a helpful and educational response.`;
    }

    static enhanceResponseForLearning(response, originalMessage, englishLearningResult) {
        return JSON.stringify({
            originalMessage: originalMessage,
            correctedResponse: englishLearningResult.correctedMessage,
            aiResponse: response,
            learningFeedback: englishLearningResult.learningFeedback
        });
    }

    static processResponse(data) {
        try {
            console.log('Raw Processing Data:', JSON.stringify(data, null, 2));
    
            // Nhiều cách xử lý response khác nhau
            if (Array.isArray(data)) {
                console.log('Array Response detected');
                const generatedTexts = data
                    .filter(item => item.generated_text)
                    .map(item => item.generated_text);
    
                if (generatedTexts.length > 0) {
                    return this.cleanResponse(generatedTexts[0]);
                }
            }
    
            if (data && typeof data === 'object' && data.generated_text) {
                console.log('Object Response detected');
                return this.cleanResponse(data.generated_text);
            }
    
            if (typeof data === 'string') {
                console.log('String Response detected');
                return this.cleanResponse(data);
            }
    
            console.log('No valid response format found');
            return null;
        } catch (error) {
            console.error('Detailed Processing Error:', error);
            return null;
        }
    }

    static cleanResponse(text) {
        if (!text) return null;
        
        return text
            .trim()
            .replace(/^.*?:\s*/, '') // Loại bỏ phần tiền tố như "Response:" 
            .replace(/\s+/g, ' ')
            .replace(/[^\w\s.,!?]/g, '')
            .substring(0, 500);
    }

    static fallbackResponse(message) {
    const fallbackResponses = [
        `I apologize, but I can't generate a response for "${message}" right now.`,
        `Let's try a different approach for "${message}".`,
        `Could you rephrase "${message}" differently?`,
        `I'm having trouble processing "${message}" at the moment.`
    ];

    const response = fallbackResponses[Math.floor(Math.random() * fallbackResponses.length)];
    console.log('Fallback Response:', response);
    return response;
}


    static handleError(res, error) {
        console.error('Detailed Chatbot Error:', error);

        const errorTypes = {
            default: 'An unexpected error occurred',
            network: 'Network error. Please check your connection.',
            apiKey: 'Invalid API key or authentication failed',
            timeout: 'Request timed out. Please try again.',
            modelLimit: 'AI model is currently at capacity',
            serviceUnavailable: 'The service is currently unavailable. Please try again later.'
        };

        let statusCode = 500;
        let message = errorTypes.default;

        if (error.response) {
            switch (error.response.status) {
                case 401:
                    message = errorTypes.apiKey;
                    statusCode = 401;
                    break;
                case 403:
                    message = 'Access denied. Please check your API key and permissions.';
                    statusCode = 403;
                    break;
                case 404:
                    message = 'Model not found';
                    statusCode = 404;
                    break;
                case 429:
                    message = errorTypes.modelLimit;
                    statusCode = 429;
                    break;
                case 503:
                    message = errorTypes.serviceUnavailable;
                    statusCode = 503;
                    break;
            }
        } else if (error.code === 'ECONNABORTED') {
            message = errorTypes.timeout;
        }

        console.error({
            status: statusCode,
            message: message,
            originalError: error.toString()
        });

        res.status(statusCode).json({ 
            error: message,
            details: error.toString() 
        });
    }
}

module.exports = ChatbotController;
