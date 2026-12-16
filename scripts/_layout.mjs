import { existsSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const portRoot = resolve(dirname(fileURLToPath(import.meta.url)), '..');
export function resolveKimiRoot(portRootDir = portRoot) {
  if (process.env.KIMI_ROOT) return resolve(process.env.KIMI_ROOT);
  return resolve(portRootDir, '..', 'kimi-code');
}
export function resolvePortRoot() {
  return portRoot;
}

// 兼容上游：KIMI_ROOT 指向配方仓库自身时，视为无源码树。
export function hasSourceTree(root) {
  return existsSync(resolve(root, 'package.json')) && existsSync(resolve(root, 'apps', 'kimi-code'));
}
