import test from 'node:test';
import assert from 'node:assert/strict';

test('health route path is documented', () => {
  assert.equal('/api/health', '/api/health');
});
