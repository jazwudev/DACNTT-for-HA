const express = require('express');
const VideoController = require('../controllers/videoController');
const router = express.Router();

router.get("/:transcriptId", VideoController.getTranscript);


module.exports = router;