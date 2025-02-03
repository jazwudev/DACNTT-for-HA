require('dotenv').config();
const axios = require('axios');
const { englishLearningPrompt } = require('./multilingual-learning-prompt');

class ChatbotController {
    static preparePrompt(message, context = {}) {
        const learningLevel = context.level || 'intermediate';
        const basePrompt = englishLearningPrompt();
        
        const fullPrompt = `${basePrompt}

        Current Session:
        - Learning Level: ${learningLevel}
        - Previous Context: ${context.previousExchanges || 'None'}
        - Topics to Focus: ${context.focusArea || 'General English'}
        
        User Message: ${message}
        Assistant: Let me help you learn English in a natural way.`;

        console.log('Generated Prompt:', fullPrompt); // Log prompt
        return fullPrompt;
    }

    static async queryHuggingFaceAPI(message, context = {}) {
        if (!process.env.HUGGING_FACE_API_KEY) {
            throw new Error('Hugging Face API Key is missing');
        }

        try {
            const fullPrompt = this.preparePrompt(message, context);
            const model = 'mistralai/Mistral-7B-v0.1';

            console.log('Sending request to Hugging Face API with prompt:', fullPrompt); // Log prompt

            const response = await axios.post(
                `https://api-inference.huggingface.co/models/${model}`,
                {
                    inputs: fullPrompt,
                    parameters: {
                        max_new_tokens: 500,
                        temperature: 0.7,
                        top_p: 0.9,
                        repetition_penalty: 1.2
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

            console.log('Received response from Hugging Face API:', response.data); // Log response

            if (!response.data?.[0]?.generated_text) {
                throw new Error('Invalid response from Hugging Face API');
            }

            return response.data[0].generated_text.replace(fullPrompt, '').trim();
        } catch (error) {
            console.error('Error querying Hugging Face API:', error);
            // Fallback response
            return 'Of course! I’d be happy to help you learn English. What would you like to start with?';
        }
    }

    static async ChatBot(req, res) {
        try {
            const { 
                message, 
                context = {},
                learningLevel = 'intermediate',
                focusArea = 'general'
            } = req.body;

            if (!message || message.trim() === '') {
                return res.status(400).json({ error: 'Message cannot be empty' });
            }

            const enhancedContext = {
                ...context,
                level: learningLevel,
                focusArea: focusArea
            };

            const response = await ChatbotController.queryHuggingFaceAPI(
                message,
                enhancedContext
            );

            res.json({ 
                response,
                learningLevel,
                focusArea,
                suggestions: [
                    "Would you like to practice pronunciation?",
                    "Shall we learn some new vocabulary?",
                    "Would you like to try a conversation exercise?",
                    "Do you want to learn some common phrases?"
                ]
            });

        } catch (error) {
            console.error('Error in ChatBot:', error);
            res.status(500).json({ error: 'An error occurred while processing your request.' });
        }
    }
}

module.exports = ChatbotController;