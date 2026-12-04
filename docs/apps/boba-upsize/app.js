/* Independent Bernoulli trials; retained draws use their own n and estimated SE. */
'use strict';
const $ = id => document.getElementById(id);
const fixedPi = 0.65;
const draws = [];
const pct = p => `${(100 * p).toFixed(1)}%`;
let view = 'sample';
const n = () => Number($('n').value);
const text = (id, value) => { $(id).textContent = value; };
function selectTab(next) {
  view = next;
  for (const name of ['sample', 'proportions', 'clt']) {
    $(name).hidden = name !== view;
    $(`tab-${name}`).setAttribute('aria-selected', String(name === view));
    $(`tab-${name}`).tabIndex = name === view ? 0 : -1;
  }
  document.body.classList.toggle('clt', view === 'clt');
  render();
}
const names = ['sample', 'proportions', 'clt'];
for (const name of names) {
  $(`tab-${name}`).addEventListener('click', () => selectTab(name));
  $(`tab-${name}`).addEventListener('keydown', event => {
    if (!['ArrowRight', 'ArrowLeft', 'Home', 'End'].includes(event.key)) return;
    event.preventDefault();
    const index = event.key === 'Home' ? 0 : event.key === 'End' ? 2 : (names.indexOf(name) + (event.key === 'ArrowRight' ? 1 : 2)) % 3;
    selectTab(names[index]); $(`tab-${names[index]}`).focus();
  });
}
function svgChart(values, labels, {max = 1, reference, yLabel = '', chartLabel = yLabel, latest = false, colours, chartId, width = 460} = {}) {
  const container = chartId ? $(chartId) : null;
  width = Math.max(width, container?.clientWidth || 0);
  const height = Math.max(185, container?.clientHeight || 0);
  const left = 52, right = width - 12, top = 24, bottom = height - 35;
  const y = v => bottom - v / max * (bottom - top);
  const step = (right - left) / values.length;
  let marks = '';
  for (let i = 0; i <= 4; i++) {
    const v = yLabel === 'Number of customers' ? Math.round(max * i / 4) : max * i / 4;
    marks += `<line x1="${left}" y1="${y(v)}" x2="${right}" y2="${y(v)}" stroke="#e5e5e5"/><text x="${left - 8}" y="${y(v) + 4}" text-anchor="end">${max <= 1 ? v.toFixed(2) : Number(v.toFixed(1))}</text>`;
  }
  values.forEach((v, i) => {
    const x = left + step * i + step * .17;
    const colour = colours?.[i] || (latest && i !== values.length - 1 ? '#bbd2e3' : '#4682b4');
    marks += `<rect x="${x}" y="${y(v)}" width="${step * .66}" height="${bottom - y(v)}" fill="${colour}"><title>${labels[i]}: ${v.toFixed(3)}</title></rect>`;
    if (labels[i] !== '') marks += `<text x="${left + step * (i + .5)}" y="${bottom + 23}" text-anchor="middle">${labels[i]}</text>`;
  });
  if (reference !== undefined) marks += `<line x1="${left}" x2="${right}" y1="${y(reference)}" y2="${y(reference)}" stroke="#b22222" stroke-dasharray="6 4" stroke-width="2"/><text x="${right}" y="${y(reference) - 5}" text-anchor="end" fill="#b22222">π = ${reference}</text>`;
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${width} ${height}" role="img" aria-label="${chartLabel}" style="font:14px Arial"><title>${chartLabel}</title><text x="${left}" y="11">${yLabel}</text>${marks}</svg>`;
}
function render() {
  const last = draws.at(-1);
  text('yes', last ? last.yes : '—'); text('no', last ? last.n - last.yes : '—');
  text('p', last ? last.p.toFixed(3) : '—');
  text('latest-p', last ? last.p.toFixed(3) : '—');
  text('se', last ? last.se.toFixed(3) : '—');
  $('dots').replaceChildren();
  if (last) for (const success of last.outcomes) {
    const dot = document.createElement('span'); dot.className = `dot${success ? '' : ' no'}`;
    dot.title = success ? 'Upsize (1)' : 'No upsize (0)'; $('dots').append(dot);
  }
  $('dots').setAttribute('aria-label', last ? `${last.yes} customers upsize; ${last.n - last.yes} do not` : 'No sample yet');
  $('counts').innerHTML = svgChart(last ? [last.yes, last.n - last.yes] : [0, 0], ['1: upsize', '0: no upsize'], {chartId:'counts', max:last?.n || n(), yLabel:'Number of customers', colours:['#4682b4', '#f08080']});
  text('sample-note', last ? `Latest draw: p̂ = ${last.yes} / ${last.n} = ${last.p.toFixed(3)} (${pct(last.p)}). Next draw uses n = ${n()}.` : 'Draw a sample to see who takes up the offer. Population π = 0.65 is an illustrative assumption.');
  $('history').innerHTML = draws.length ? svgChart(draws.map(d => d.p), draws.map((_, i) => draws.length <= 25 || i % Math.ceil(draws.length / 20) === 0 ? String(i + 1) : ''), {chartId:'history', reference:fixedPi, latest:true, yLabel:'Sample proportion p̂ · draw number on horizontal axis', width:Math.max(900, draws.length * 18)}) : '<p class="note">Draw samples to compare their proportions.</p>';
  renderCLT();
}
function renderCLT() {
  const pi = Number($('pi').value), size = n(), np = size * pi, nq = size * (1 - pi);
  const pass = np >= 5 - 1e-10 && nq >= 5 - 1e-10;
  for (const [id, value] of [['np', np], ['nq', nq]]) {
    text(id, `${value.toFixed(2)} ${value >= 5 - 1e-10 ? '≥ 5 ✓' : '< 5'}`);
    $(id).className = value >= 5 - 1e-10 ? 'pass' : 'fail';
  }
  text('condition', pass ? 'Yes ✓' : 'No'); $('condition').className = pass ? 'pass' : 'fail';
  $('bernoulli').innerHTML = svgChart([pi, 1 - pi], ['1: upsize', '0: no upsize'], {chartId:'bernoulli', yLabel:'', chartLabel:'Proportion taking up or declining an upsize', colours:['#4682b4', '#f08080']});
  // Exact binomial probabilities, including degenerate endpoint populations.
  const probabilities = Array.from({length:size + 1}, (_, k) => {
    if (pi === 0) return Number(k === 0);
    if (pi === 1) return Number(k === size);
    let choose = 1;
    for (let j = 1; j <= k; j++) choose *= (size - j + 1) / j;
    return choose * pi ** k * (1 - pi) ** (size - k);
  });
  $('distribution').innerHTML = svgChart(probabilities, probabilities.map((_, k) => k % Math.ceil(size / 5) === 0 ? (k / size).toFixed(1) : ''), {chartId:'distribution', max:Math.max(...probabilities) * 1.15, yLabel:'Exact probability · sample proportion p̂'});
  text('clt-note', `${pass ? 'Both expected counts are at least 5: a Normal approximation may be reasonable.' : 'At least one expected count is below 5: the Normal approximation rule is not met.'} Right: exact probabilities for p̂ = X/n.`);
}
$('draw').addEventListener('click', () => {
  const outcomes = Array.from({length:n()}, () => Number(Math.random() < fixedPi));
  const yes = outcomes.reduce((a, b) => a + b, 0), p = yes / n();
  draws.push({n:n(), yes, p, se:Math.sqrt(p * (1 - p) / n()), outcomes}); render();
});
$('reset').addEventListener('click', () => { draws.length = 0; render(); });
$('n').addEventListener('input', render);
$('pi').addEventListener('input', renderCLT);
render();

window.addEventListener('resize', render);
