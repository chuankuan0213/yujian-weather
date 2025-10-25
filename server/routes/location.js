const express = require('express');
const router = express.Router();
const axios = require('axios');
const config = require('../config/config');

// 位置查询
router.get('/location', async (req, res) => {
    try {
        const req_location = req.query.location;
        console.log("req_location:", req_location);
        const response = await axios.get(`${config.amap.apiUrl}geo?address=${req_location}&output=JSON&key=${config.amap.key}`);
        const geocodes = response.data.geocodes;
        if (Array.isArray(geocodes) && geocodes.length > 0) {
            console.log("geocodes[0]:", geocodes[0]);
            res.json(geocodes[0]);
        } else {
            console.error("No geocodes found or invalid format");
            res.status(404).send("No geocodes found for the specified location");
        }    
    } catch (error) {
        console.error("Error fetching data:", error.response ? error.response.data : error.message);
        res.status(error.response ? error.response.status : 500).send(error.message);
    }
});

module.exports = router;