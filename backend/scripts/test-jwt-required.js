'use strict';

const { spawnSync } = require('child_process');
const path = require('path');

const root = path.join(__dirname, '..');

const child = spawnSync(process.execPath, ['-e', `
  const dotenv = require('dotenv');
  dotenv.config = function () { return { parsed: {} }; };
  delete process.env.JWT_SECRET;
  require('./src/index.js');
  console.error('UNEXPECTED: server kept running without JWT_SECRET');
  process.exit(0);
`], {
  cwd: root,
  env: { PATH: process.env.PATH, HOME: process.env.HOME || '/tmp' },
  encoding: 'utf8',
  timeout: 8000,
});

const output = `${child.stdout || ''}\n${child.stderr || ''}`;
if (child.status !== 1 || !output.includes('JWT_SECRET')) {
  console.error('A API deveria encerrar com código 1 quando JWT_SECRET está ausente.');
  console.error('status:', child.status, 'signal:', child.signal);
  console.error(output);
  process.exit(1);
}

console.log('ok: API recusa iniciar sem JWT_SECRET');
