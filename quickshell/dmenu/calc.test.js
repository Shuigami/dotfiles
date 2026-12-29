const test = require('node:test');
const assert = require('node:assert');
const { calculate } = require('./calc.js');

test('arithmetic follows the usual precedence', () => {
	const cases = { '2+3*4': 14, '(2+3)*4': 20, '2^3^2': 512, '-2^2': -4, '10-4-3': 3, '7%4': 3, '1,5 x 2': 3, '0.1+0.2': 0.3, '2*-3': -6 };
	for (const [text, value] of Object.entries(cases)) assert.equal(calculate(text), value, text);
});

test('anything else is not a calculation', () => {
	for (const text of ['', '42', 'code', '2+', '(1+2', '1/0', '3 apples', '1..2+1', '()']) assert.equal(calculate(text), null, text);
});
