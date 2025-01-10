const { admin, database } = require('../../services/firebaseService');
const Group = require('../models/Group');
const Message = require('../models/Message');
class ChatController {
    static async createGroup(req, res) {
        const { name, createdBy, members } = req.body;
    
        try {
          const creatorRef = database.ref(`users/${createdBy}`);
          const creatorSnapshot = await creatorRef.once('value');
          if (!creatorSnapshot.exists()) {
            return res.status(404).json({ message: 'Creator not found' });
          }

          const membersPromises = members.map(async (memberId) => {
            const memberRef = database.ref(`users/${memberId}`);
            const memberSnapshot = await memberRef.once('value');
            return memberSnapshot.exists();
          });
    
          const membersExist = await Promise.all(membersPromises);
          if (membersExist.includes(false)) {
            return res.status(404).json({ message: 'One or more members not found' });
          }

          const group = new Group({
            name,
            createdBy,
            members,
            createdAt: Date.now(),
          });
    
          await group.save();
          res.status(201).json({ message: 'Group created successfully', group });
        } catch (err) {
          res.status(500).json({ error: 'Failed to create group', details: err.message });
        }
      }

      static async sendMessage(req, res) {
        const { groupId, senderId, content } = req.body;
    
        try {
          const senderRef = database.ref(`users/${senderId}`);
          const senderSnapshot = await senderRef.once('value');
          if (!senderSnapshot.exists()) {
            return res.status(404).json({ message: 'Sender not found' });
          }

          const group = await Group.findById(groupId);
          if (!group) {
            return res.status(404).json({ message: 'Group not found' });
          }

          if (!group.members.includes(senderId)) {
            return res.status(403).json({ message: 'Sender is not a member of the group' });
          }

          const message = new Message({
            group: groupId,
            sender: senderId,
            content,
            timestamp: Date.now(),
          });
    
          await message.save();
          res.status(201).json({ message: 'Message sent successfully', message });
        } catch (err) {
          res.status(500).json({ error: 'Failed to send message', details: err.message });
        }
      }

      static async getGroupMessages(req, res) {
        const { groupId } = req.params;
    
        try {
            // Kiểm tra xem nhóm có tồn tại không
            const group = await Group.findById(groupId);
            if (!group) {
                return res.status(404).json({ message: 'Group not found' });
            }
    
            // Lấy tất cả tin nhắn trong nhóm
            const messages = await Message.find({ group: groupId });
    
            // Lấy thông tin người gửi từ Firebase và gộp vào tin nhắn
            const messagesWithSenders = await Promise.all(
                messages.map(async (message) => {
                    const senderId = message.sender; // Lấy senderId từ MongoDB
                    const senderRef = database.ref(`users/${senderId}`); // Truy vấn Firebase
                    const senderSnapshot = await senderRef.once('value');
                    const senderData = senderSnapshot.val(); // Lấy thông tin người gửi từ Firebase
    
                    return {
                        ...message.toObject(), // Chuyển đổi Mongoose document thành plain object
                        sender: {
                            displayName: senderData?.displayName || 'Unknown', // Lấy displayName từ Firebase
                            photoUrl: senderData?.photoUrl || null, // Lấy photoUrl từ Firebase
                            id: senderId || null, // Lấy uid từ Firebase
                        },
                    };
                })
            );
    
            // Trả về tin nhắn kèm thông tin người gửi
            res.status(200).json(messagesWithSenders);
        } catch (err) {
            console.error('Error fetching messages:', err); // Log lỗi để debug
            res.status(500).json({ error: 'Failed to fetch messages', details: err.message });
        }
    }

    static async addUserToGroup(req, res) {
      const { groupId } = req.params;
      const { userId } = req.body;
  
      try {
          // Kiểm tra xem nhóm có tồn tại không
          const group = await Group.findById(groupId);
          if (!group) {
              return res.status(404).json({ message: 'Group not found' });
          }
  
          // Kiểm tra xem người dùng có tồn tại trong Firebase không
          const userRef = database.ref(`users/${userId}`);
          const userSnapshot = await userRef.once('value');
          if (!userSnapshot.exists()) {
              return res.status(404).json({ message: 'User not found' });
          }
  
          // Kiểm tra xem người dùng đã ở trong nhóm chưa
          if (group.members.includes(userId)) {
              return res.status(400).json({ message: 'User is already in the group' });
          }
  
          // Thêm người dùng vào nhóm
          group.members.push(userId);
          await group.save();
  
          // Trả về thông báo thành công
          res.status(200).json({ message: 'User added to the group successfully', group });
      } catch (err) {
          console.error('Error inviting user to group:', err);
          res.status(500).json({ error: 'Failed to invite user to group', details: err.message });
      }
  }

      static async getUserGroups(req, res) {
        const { userId } = req.params;
      
        try {
          const userRef = database.ref(`users/${userId}`);
          const userSnapshot = await userRef.once('value');
          if (!userSnapshot.exists()) {
            return res.status(404).json({ message: 'User not found' });
          }
      
          const groups = await Group.find({ members: userId });
      
          const groupsWithLastMessage = await Promise.all(
            groups.map(async (group) => {
              const lastMessage = await ChatController.getLastMessage(group._id);
      
              let senderDisplayName = null;
              if (lastMessage && lastMessage.sender) {
                const senderRef = database.ref(`users/${lastMessage.sender}`);
                const senderSnapshot = await senderRef.once('value');
                if (senderSnapshot.exists()) {
                  const senderData = senderSnapshot.val();
                  senderDisplayName = senderData.displayName;
                }
              }
      
              return {
                ...group.toObject(),
                lastMessage: lastMessage ? {
                  content: lastMessage.content,
                  sender: senderDisplayName,
                  timestamp: lastMessage.timestamp,
                } : null,
              };
            })
          );
      
          res.status(200).json(groupsWithLastMessage);
        } catch (err) {
          res.status(500).json({ error: 'Failed to fetch user groups', details: err.message });
        }
      }

      static async getLastMessage(groupId) {
        try {
          const lastMessage = await Message.findOne({ group: groupId })
            .sort({ timestamp: -1 })
            .limit(1);
      
          return lastMessage;
        } catch (err) {
          console.error('Failed to fetch last message:', err);
          return null;
        }
      }
}

module.exports = ChatController;