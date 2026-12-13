import assert from 'node:assert/strict';
import { test } from 'node:test';
import { verifyYaneuraouVersion } from '../src/version.js';

test('verifyYaneuraouVersion accepts NAGISA V4 and supported YaneuraOu versions', () => {
  verifyYaneuraouVersion('NAGISA_V4 NNUE 9.80git 64AVX2 TOURNAMENT');
  verifyYaneuraouVersion('YaneuraOu NNUE 9.00 64AVX2');
  verifyYaneuraouVersion('NAGISA_V10 NNUE 9.90');
  verifyYaneuraouVersion('NAGISA_V4 NNUE 9.80git   64AVX2 TOURNAMENT');
});

test('verifyYaneuraouVersion rejects an older YaneuraOu version', () => {
  assert.throws(
    () => verifyYaneuraouVersion('YaneuraOu NNUE 7.63 64AVX2'),
    /YaneuraOu version is too old/,
  );
});

test('verifyYaneuraouVersion rejects unrelated engine names with NNUE versions', () => {
  assert.throws(
    () => verifyYaneuraouVersion('Fairy-Stockfish 140226 NNUE 10.1'),
    /Can't identify YaneuraOu version/,
  );
  assert.throws(
    () => verifyYaneuraouVersion('Other YaneuraOu NNUE 9.80'),
    /Can't identify YaneuraOu version/,
  );
});

test('verifyYaneuraouVersion requires the canonical prefix and a complete version token', () => {
  for (const name of [
    'nagisa_v4 NNUE 9.80',
    'NAGISA_V4  NNUE 9.80',
    'NAGISA_V4 NNUE  9.80',
    'NAGISA_V4 NNUE 9.80gitsuffix 64AVX2',
    'YaneuraOu NNUE 9.00. 64AVX2',
  ]) {
    assert.throws(
      () => verifyYaneuraouVersion(name),
      /Can't identify YaneuraOu version/,
      name,
    );
  }
});
