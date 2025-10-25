const express = require('express');
const cors = require('cors');
const app = express();
const bodyParser = require('body-parser');
const config = require('./config/config');
const weatherRoutes = require('./routes/weather');
const locationRoutes = require('./routes/location');

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

app.use(bodyParser.raw({ type: 'text/xml', limit: '10mb' }));

app.use('/', weatherRoutes);
app.use('/', locationRoutes);

app.listen(config.server.port, () => {
  console.log(`port -- ${config.server.port}`);
});