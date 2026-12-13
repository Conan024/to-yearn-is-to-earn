const express = require('express');
const { execFile } = require('child_process');
const path = require('path');

const app = express();
app.use(express.json());
app.use(express.static('public'));

const CATALOG = [
  { id: 1, name: 'Where Did I Go Wrong?', price: 549.00, stock: 12, category: 'Regret & Closure' },
  { id: 2, name: "What's in Him That's Not in Me?", price: 620.50, stock: 10, category: 'Unrequited Love' },
  { id: 3, name: 'Eight Years & Still Counting', price: 480.00, stock: 15, category: 'Deep Yearning' },
  { id: 4, name: 'Drafts I Never Sent at 2 AM', price: 750.00, stock: 8, category: 'Heartbreak Anthology' }
];

app.get('/api/products', (req, res) => {
  res.json(CATALOG);
});

app.post('/api/checkout', (req, res) => {
  const { quantities = [0, 0, 0, 0], payment = 0 } = req.body;

  const q1 = String(Math.max(0, parseInt(quantities[0] || 0, 10))).padStart(2, '0');
  const q2 = String(Math.max(0, parseInt(quantities[1] || 0, 10))).padStart(2, '0');
  const q3 = String(Math.max(0, parseInt(quantities[2] || 0, 10))).padStart(2, '0');
  const q4 = String(Math.max(0, parseInt(quantities[3] || 0, 10))).padStart(2, '0');
  const payCents = String(Math.round(Math.max(0, parseFloat(payment || 0)) * 100)).padStart(9, '0');

  const argString = `${q1} ${q2} ${q3} ${q4} ${payCents}`;
  const cobolBinary = path.join(__dirname, 'backend', 'checkout');

  execFile(cobolBinary, [argString], (err, stdout, stderr) => {
    if (err) {
      return res.status(500).json({ error: 'COBOL execution failed', details: stderr || err.message });
    }

    const parsed = {};
    stdout.trim().split('|').forEach(pair => {
      const [key, value] = pair.split('=');
      if (key) parsed[key.toLowerCase()] = value;
    });

    if (parsed.status === 'EMPTY_CART') {
      return res.status(400).json({ error: 'Your bag is empty—just like my inbox. Pick at least one book.' });
    }
    if (parsed.status === 'OUT_OF_STOCK') {
      return res.status(400).json({ error: 'Requested quantity exceeds available copies in COBOL.' });
    }
    if (parsed.status === 'INSUFFICIENT_PAY') {
      return res.status(400).json({ error: 'Cash payment is short—just like the time we had.', summary: parsed });
    }

    res.json(parsed);
  });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`ToYearnIsToEarn running on http://localhost:${PORT}`));
