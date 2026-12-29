const test = require('node:test');
const assert = require('node:assert');
const { recordLaunch, rank } = require('./ranking.js');

const DAY = 24 * 3600 * 1000;
const NOW = 1000 * DAY;
const app = (name, extra = {}) => ({ id: name, name, genericName: '', keywords: [], ...extra });
const names = (apps, usage, text) => rank(apps, usage, text, NOW).map(a => a.name);
const use = (id, times, daysAgo) => {
	let usage = {};
	for (let i = 0; i < times; i++) usage = recordLaunch(usage, id, NOW - daysAgo * DAY);
	return usage;
};

test('most used apps come first, the rest stay alphabetical', () => {
	assert.deepEqual(names([app('Zed'), app('Blender'), app('Anki')], use('Zed', 2, 0), ''), ['Zed', 'Anki', 'Blender']);
});

test('recent habits beat old ones', () => {
	const usage = { ...use('Old', 5, 90), ...use('New', 2, 1) };
	assert.deepEqual(names([app('Old'), app('New')], usage, ''), ['New', 'Old']);
});

test('a name prefix beats a match in the middle', () => {
	assert.deepEqual(names([app('Bitcode'), app('Code')], {}, 'code'), ['Code', 'Bitcode']);
});

test('habits settle similar matches but not poor ones', () => {
	const apps = [app('Firefox'), app('Files'), app('Profile Tool')];
	assert.equal(names(apps, use('Firefox', 3, 0), 'fi')[0], 'Firefox');
	assert.notEqual(names(apps, use('Profile Tool', 50, 0), 'fi')[0], 'Profile Tool');
});

test('keywords, initials, accents, typos in between and several words match', () => {
	assert.deepEqual(names([app('Zen', { keywords: ['Internet', 'Browser'] })], {}, 'brow'), ['Zen']);
	assert.deepEqual(names([app('Android Studio')], {}, 'as'), ['Android Studio']);
	assert.deepEqual(names([app('Éditeur')], {}, 'edi'), ['Éditeur']);
	assert.deepEqual(names([app('Alacritty')], {}, 'alcrty'), ['Alacritty']);
	assert.deepEqual(names([app('Visual Studio Code')], {}, 'code visual'), ['Visual Studio Code']);
	assert.deepEqual(names([app('Anki')], {}, 'xyz'), []);
});
