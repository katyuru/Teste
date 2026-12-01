#!/usr/bin/env node
// Teste de fumaça da versão web: abre o jogo num Chromium sem tela, espera carregar,
// tira um print e falha se houver erro no console do navegador.
// Uso: node tools/smoke_web.cjs <url> [arquivo.png]
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const url = process.argv[2];
const shot = process.argv[3] || 'tools/out/smoke.png';
if (!url) {
  console.error('Uso: node tools/smoke_web.cjs <url> [arquivo.png]');
  process.exit(2);
}

(async () => {
  const browser = await chromium.launch({
    args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'],
  });
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
  const errors = [];
  page.on('pageerror', (err) => errors.push(`pageerror: ${err.message}`));
  page.on('console', (msg) => {
    if (msg.type() === 'error') errors.push(`console: ${msg.text()}`);
    else console.log(`[${msg.type()}] ${msg.text()}`);
  });

  await page.goto(url, { waitUntil: 'load', timeout: 120000 });
  // O HTML padrão da Godot remove (ou esconde) o elemento #status quando o jogo termina de carregar.
  await page.waitForFunction(() => {
    const status = document.querySelector('#status');
    return !status || status.style.visibility === 'hidden' || getComputedStyle(status).display === 'none';
  }, null, { timeout: 120000 });
  await page.waitForTimeout(5000);

  fs.mkdirSync(path.dirname(shot), { recursive: true });
  await page.screenshot({ path: shot });
  console.log(`Print salvo em ${shot}`);
  await browser.close();

  if (errors.length) {
    console.error('❌ Erros no navegador:\n' + errors.join('\n'));
    process.exit(1);
  }
  console.log('✅ O jogo carregou sem erros.');
})().catch((err) => {
  console.error('❌ Falha no teste:', err);
  process.exit(1);
});
