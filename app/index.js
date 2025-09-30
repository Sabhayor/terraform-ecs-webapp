const express = require('express');
const app = express();
const port = process.env.PORT || 80;
app.get('/', (req, res) => {
  res.send(`<h1>Hello from ECS!</h1><p>Server time: ${new Date().toISOString()}</p>`);
});
app.listen(port, () => console.log(`App listening on port ${port}`));
