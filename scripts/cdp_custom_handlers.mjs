/**
 * Shuerte-specific custom CDP action handlers.
 *
 * Referenced from cdp-config.json:
 *   "customHandlers": "scripts/cdp_custom_handlers.mjs"
 *
 * Each handler receives { cdp, actions, actionDef, result, config }.
 */

const delay = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

async function axNames(cdp) {
  const nodes = (await cdp('Accessibility.getFullAXTree')).nodes;
  return nodes
    .filter((item) => item.name?.value)
    .map((item) => `${item.role?.value || 'unknown'}:${item.name.value}`);
}

async function clickAx(cdp, text, roles = ['button', 'StaticText']) {
  const nodes = (await cdp('Accessibility.getFullAXTree')).nodes;
  let node = nodes.find(
    (item) =>
      roles.includes(item.role?.value) &&
      item.name?.value === text &&
      item.backendDOMNodeId,
  );
  if (!node) {
    node = nodes.find(
      (item) =>
        roles.includes(item.role?.value) &&
        (item.name?.value || '').includes(text) &&
        item.backendDOMNodeId,
    );
  }
  if (!node) throw new Error(`AX node not found: ${roles.join('|')}:${text}`);
  const box = await cdp('DOM.getBoxModel', {
    backendNodeId: node.backendDOMNodeId,
  });
  const q = box.model.border;
  const x = (q[0] + q[2] + q[4] + q[6]) / 4;
  const y = (q[1] + q[3] + q[5] + q[7]) / 4;
  await cdp('Input.dispatchMouseEvent', {
    type: 'mousePressed', x, y, button: 'left', clickCount: 1,
  });
  await cdp('Input.dispatchMouseEvent', {
    type: 'mouseReleased', x, y, button: 'left', clickCount: 1,
  });
  await delay(420);
}

// ---------- Exported handlers ----------

export async function solveNumbers({ cdp, actionDef }) {
  const total = actionDef.total || 25;
  for (let value = 1; value <= total; value += 1) {
    await clickAx(cdp, String(value));
  }
  await delay(900);
  return { type: 'custom', handler: 'solveNumbers', total, status: 'passed' };
}

export async function solveLetters({ cdp }) {
  for (let code = 65; code <= 89; code += 1) {
    await clickAx(cdp, String.fromCharCode(code));
  }
  await delay(900);
  return { type: 'custom', handler: 'solveLetters', status: 'passed' };
}

const POEMS = [
  ['静夜思', ['床前明月光，', '疑是地上霜。', '举头望明月，', '低头思故乡。']],
  ['春晓', ['春眠不觉晓，', '处处闻啼鸟。', '夜来风雨声，', '花落知多少。']],
  ['登鹳雀楼', ['白日依山尽，', '黄河入海流。', '欲穷千里目，', '更上一层楼。']],
  ['悯农', ['锄禾日当午，', '汗滴禾下土。', '谁知盘中餐，', '粒粒皆辛苦。']],
  ['咏鹅', ['鹅，鹅，鹅，', '曲项向天歌。', '白毛浮绿水，', '红掌拨清波。']],
  ['江雪', ['千山鸟飞绝，', '万径人踪灭。', '孤舟蓑笠翁，', '独钓寒江雪。']],
  ['寻隐者不遇', ['松下问童子，', '言师采药去。', '只在此山中，', '云深不知处。']],
  ['鹿柴', ['空山不见人，', '但闻人语响。', '返景入深林，', '复照青苔上。']],
  ['绝句', ['两个黄鹂鸣翠柳，', '一行白鹭上青天。', '窗含西岭千秋雪，', '门泊东吴万里船。']],
  ['望庐山瀑布', ['日照香炉生紫烟，', '遥看瀑布挂前川。', '飞流直下三千尺，', '疑是银河落九天。']],
];

export async function solvePoem({ cdp }) {
  const names = await axNames(cdp);
  const joined = names.join('\n');
  const poem = POEMS.find(([title]) => joined.includes(title));
  if (!poem) throw new Error('Poem title not found in AX tree.');
  for (const line of poem[1]) {
    await clickAx(cdp, line, ['button', 'StaticText']);
  }
  await delay(900);
  return {
    type: 'custom',
    handler: 'solvePoem',
    poemTitle: poem[0],
    status: 'passed',
  };
}
