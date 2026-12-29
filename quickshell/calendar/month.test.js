const test = require('node:test');
const assert = require('node:assert');
const { monthGrid } = require('./month.js');

test('weeks start on Monday and today is marked once', () => {
	const cells = monthGrid(2026, 11, new Date(2026, 11, 29)); // 1 Dec 2026 is a Tuesday
	assert.equal(cells.length, 42);
	assert.deepEqual([cells[0].day, cells[0].inMonth], [30, false]);
	assert.deepEqual([cells[1].day, cells[1].inMonth], [1, true]);
	assert.deepEqual(cells.filter(c => c.isToday).map(c => c.day), [29]);
	assert.equal(cells.filter(c => c.inMonth).length, 31);
});

test('leap February', () => {
	assert.equal(monthGrid(2028, 1, new Date(2026, 0, 1)).filter(c => c.inMonth).length, 29);
});
