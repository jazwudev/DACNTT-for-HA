require('dotenv').config();
const axios = require('axios');
const cors = require('cors'); // Thêm CORS middleware

class ChatbotController {
    
    static async ChatBot(req, res) {
        try {
            const { message } = req.body;

            if (!message || message.trim() === '') {
                return res.status(400).json({ error: 'Message cannot be empty' });
            }
            
            ChatbotController.setCORSHeaders(res);

            if (req.method === 'OPTIONS') {
                return res.status(200).end();
            }

            ChatbotController.setSSEHeaders(res);

            const selectedModel = ChatbotController.selectAppropriateModel(message);
            const response = await ChatbotController.queryHuggingFaceAPI(message, selectedModel);
            ChatbotController.streamResponse(res, response);

        } catch (error) {
            ChatbotController.handleError(res, error);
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
        const words = text.split(/\s+/);
      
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
            'mistralai/Mistral-7B-v0.1', // Mistral 7B
            'meta-llama/Llama-2-7b-chat-hf', // LLaMA 2 7B
            'tiiuae/falcon-7b-instruct' // Falcon 7B
        ];
    
        // Chọn model phù hợp với nội dung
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
    
        // Tìm model phù hợp với từ khóa
        for (const selector of modelSelectors) {
            if (selector.keywords.some(keyword => 
                message.toLowerCase().includes(keyword)
            )) {
                return selector.model;
            }
        }
    
        // Trả về model mặc định ngẫu nhiên
        return models[Math.floor(Math.random() * models.length)];
    }
    

    static async queryHuggingFaceAPI(message, model) {
        const apiEndpoint = 'https://api-inference.huggingface.co/models/';
        const models = [
            'mistralai/Mistral-7B-v0.1', // Mistral 7B
            'meta-llama/Llama-2-7b-chat-hf', // LLaMA 2 7B
            'tiiuae/falcon-7b-instruct' // Falcon 7B
        ];
    
        for (const currentModel of models) {
            try {
                console.log(`Attempting to query model: ${currentModel}`);
    
                const response = await axios.post(
                    `${apiEndpoint}${currentModel}`, 
                    {
                        inputs: message,
                        parameters: {
                            max_new_tokens: 100,
                            temperature: 0.7,
                            top_p: 0.9,
                            top_k: 50,
                            repetition_penalty: 1.2,
                            do_sample: true
                        }
                    },
                    {
                        headers: {
                            'Authorization': `Bearer ${process.env.HUGGING_FACE_API_KEY}`,
                            'Content-Type': 'application/json'
                        },
                        timeout: 30000
                    }
                );
    
                // Xử lý phản hồi với nhiều định dạng
                const processedResponse = this.processResponse(response.data);
                
                if (processedResponse) {
                    console.log(`Successfully generated response with ${currentModel}`);
                    return processedResponse;
                }
            } catch (error) {
                console.error(`Error with model ${currentModel}:`, error.message);
                
                // Kiểm tra lỗi cụ thể
                if (error.response) {
                    console.error('Response status:', error.response.status);
                    console.error('Response data:', error.response.data);
                }
            }
        }
    
        // Nếu tất cả model đều thất bại, sử dụng fallback
        return this.fallbackResponse(message);
    }

    static fallbackResponse(message) {
        const fallbackResponses = [
            "I'm having trouble understanding that right now. Could you rephrase?",
            "I apologize, but I cannot generate a response at the moment.",
            "Let's try a different approach. Could you provide more context?",
            "I'm experiencing some technical difficulties. Please try again later."
        ];
    
        // Trả về phản hồi ngẫu nhiên
        return fallbackResponses[Math.floor(Math.random() * fallbackResponses.length)];
    }

    static processResponse(data) {
        try {
            // Kiểm tra nhiều định dạng phản hồi
            if (Array.isArray(data)) {
                // Trường hợp Hugging Face trả về mảng
                if (data[0] && data[0].generated_text) {
                    return data[0].generated_text;
                }
                
                // Trường hợp mảng văn bản
                if (data.length > 0 && typeof data[0] === 'string') {
                    return data[0];
                }
            }
    
            // Kiểm tra đối tượng
            if (data && data.generated_text) {
                return data.generated_text;
            }
    
            // Kiểm tra chuỗi trực tiếp
            if (typeof data === 'string') {
                return data;
            }
    
            console.error('Unexpected response format:', data);
            return null;
        } catch (error) {
            console.error('Error processing response:', error);
            return null;
        }
    }
    
    

    static handleError(res, error) {
        console.error('Detailed Chatbot Error:', error);
    
        const errorTypes = {
            default: 'An unexpected error occurred',
            network: 'Network error. Please check your connection.',
            apiKey: 'Invalid API key or authentication failed',
            timeout: 'Request timed out. Please try again.',
            modelLimit: 'AI model is currently at capacity'
        };
    
        let statusCode = 500;
        let message = errorTypes.default;
    
        // Phân loại lỗi chi tiết
        if (error.response) {
            switch (error.response.status) {
                case 401:
                    message = errorTypes.apiKey;
                    statusCode = 401;
                    break;
                case 404:
                    message = 'Model not found';
                    statusCode = 404;
                    break;
                case 429:
                    message = errorTypes.modelLimit;
                    statusCode = 429;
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