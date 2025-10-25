const express = require('express');
const router = express.Router();
const weatherService = require('../services/weatherService');

router.get('/proxy', async (req, res) => {
    try {
        const locationToUse = req.query.myLocation;
        console.log("locationToUse", locationToUse);

        const data = await weatherService.getLocationWeather(locationToUse);
        
        res.json(data);
        console.log("Response data:", data); 
    } catch (error) {
        console.error("Error fetching data:", error.response ? error.response.data : error.message);
        res.status(error.response ? error.response.status : 500).send(error.message);
    }
});

module.exports = router;