let products = [];
let quantities = [0, 0, 0, 0];

async function init() {
  const res = await fetch('/api/products');
  products = await res.json();
  renderCatalog();
}

function renderCatalog() {
  const grid = document.getElementById('product-grid');
  grid.innerHTML = products.map((p, idx) => `
    <div class="card">
      <span class="badge">${p.category}</span>
      <h3>"${p.name}"</h3>
      <div class="price">PHP ${p.price.toLocaleString('en-PH', { minimumFractionDigits: 2 })}</div>
      <div class="stock">Copies Left: ${p.stock}</div>
      <div class="qty-control">
        <label>Qty:</label>
        <input type="number" min="0" max="${p.stock}" value="0" onchange="updateQty(${idx}, this.value)" />
      </div>
    </div>
  `).join('');
}

async function updateQty(index, val) {
  quantities[index] = Math.max(0, parseInt(val || 0, 10));
  await calculateOrder(0);
}

async function calculateOrder(paymentAmount) {
  const banner = document.getElementById('status-banner');
  const receipt = document.getElementById('receipt-box');
  banner.classList.add('hidden');
  if (paymentAmount === 0) receipt.classList.add('hidden');

  if (quantities.every(q => q === 0)) {
    document.getElementById('sum-items').textContent = '0';
    document.getElementById('sum-subtotal').textContent = 'PHP 0.00';
    document.getElementById('sum-discount').textContent = '- PHP 0.00';
    document.getElementById('sum-vat').textContent = 'PHP 0.00';
    document.getElementById('sum-total').textContent = 'PHP 0.00';
    return;
  }

  const res = await fetch('/api/checkout', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ quantities, payment: paymentAmount })
  });

  const data = await res.json();

  if (!res.ok) {
    banner.textContent = data.error;
    banner.classList.remove('hidden');
    if (data.summary) updateTotalsUI(data.summary);
    return;
  }

  updateTotalsUI(data);

  if (data.status === 'PAID') {
    receipt.innerHTML = `
      <strong>ToYearnIsToEarn — Order Paid!</strong><br/>
      Status: ${data.status}<br/>
      Change Due: <strong>PHP ${data.change}</strong>
    `;
    receipt.classList.remove('hidden');
  }
}

function updateTotalsUI(data) {
  document.getElementById('sum-items').textContent = parseInt(data.items || 0, 10);
  document.getElementById('sum-subtotal').textContent = `PHP ${data.subtotal}`;
  document.getElementById('sum-discount').textContent = `- PHP ${data.discount}`;
  document.getElementById('sum-vat').textContent = `PHP ${data.vat}`;
  document.getElementById('sum-total').textContent = `PHP ${data.total}`;
}

document.getElementById('checkout-btn').addEventListener('click', () => {
  const pay = parseFloat(document.getElementById('payment-input').value || 0);
  if (pay <= 0) {
    const banner = document.getElementById('status-banner');
    banner.textContent = 'Please enter a valid cash payment amount.';
    banner.classList.remove('hidden');
    return;
  }
  calculateOrder(pay);
});

init();
