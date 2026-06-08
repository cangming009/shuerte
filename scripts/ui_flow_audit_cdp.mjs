import { spawn } from 'node:child_process';
import fs from 'node:fs/promises';
import http from 'node:http';
import os from 'node:os';
import path from 'node:path';
import WebSocket from 'ws';

const root = process.cwd();
const webRoot = path.join(root, 'build/web');
const automationDir = path.join(root, 'build/ui-automation/web-cdp');
const outDir = path.join(automationDir, 'screenshots');
const legacyOutDir = path.join(root, 'screenshots/ui_flow_audit_web');
const resultPath = path.join(automationDir, 'result.json');
const host = '127.0.0.1';
const webPort = 8788;
const cdpPort = 9224;
const chromePath =
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const chromeProfile = '/tmp/shuerte-ui-audit-chrome';
const appStateFile = path.join(os.tmpdir(), 'schulte_app_state.json');

const delay = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

const result = {
  id: 'APP-L1-001',
  name: '首页-测评-训练-结果-记录-我的主链路',
  layer: 'layer1-web-cdp',
  status: 'running',
  startedAt: new Date().toISOString(),
  viewport: { width: 393, height: 852 },
  steps: [],
  screenshots: [],
};

let currentStep = null;

function beginStep(id, name) {
  currentStep = {
    id,
    name,
    status: 'running',
    startedAt: new Date().toISOString(),
    actions: [],
    screenshots: [],
  };
  result.steps.push(currentStep);
}

function finishStep(status = 'passed') {
  if (!currentStep) return;
  currentStep.status = status;
  currentStep.finishedAt = new Date().toISOString();
  currentStep = null;
}

function recordAction(type, payload = {}) {
  if (!currentStep) {
    beginStep('uncategorized', '未分组操作');
  }
  const action = {
    type,
    status: payload.status ?? 'passed',
    at: new Date().toISOString(),
    ...payload,
  };
  currentStep.actions.push(action);
  return action;
}

async function writeResult(status = result.status) {
  result.status = status;
  result.finishedAt = new Date().toISOString();
  await fs.mkdir(automationDir, { recursive: true });
  await fs.writeFile(resultPath, JSON.stringify(result, null, 2));
}

async function requestJson(url, method = 'GET') {
  return await new Promise((resolve, reject) => {
    const req = http.request(url, { method }, (res) => {
      let raw = '';
      res.on('data', (chunk) => {
        raw += chunk;
      });
      res.on('end', () => {
        try {
          resolve(JSON.parse(raw));
        } catch (_) {
          reject(new Error(raw.slice(0, 500)));
        }
      });
    });
    req.on('error', reject);
    req.end();
  });
}

function spawnProcess(command, args, options = {}) {
  return spawn(command, args, {
    stdio: ['ignore', 'pipe', 'pipe'],
    ...options,
  });
}

async function waitForHttp(url, timeoutMs = 15000) {
  const started = Date.now();
  while (Date.now() - started < timeoutMs) {
    try {
      await new Promise((resolve, reject) => {
        http
          .get(url, (res) => {
            res.resume();
            resolve();
          })
          .on('error', reject);
      });
      return;
    } catch (_) {
      await delay(250);
    }
  }
  throw new Error(`Timed out waiting for ${url}`);
}

async function connectCdp(webSocketDebuggerUrl) {
  const ws = new WebSocket(webSocketDebuggerUrl);
  let nextId = 1;
  const pending = new Map();

  ws.on('message', (message) => {
    const data = JSON.parse(message.toString());
    if (data.id && pending.has(data.id)) {
      const callbacks = pending.get(data.id);
      pending.delete(data.id);
      if (data.error) {
        callbacks.reject(new Error(JSON.stringify(data.error)));
      } else {
        callbacks.resolve(data.result);
      }
    }
  });

  await new Promise((resolve) => ws.once('open', resolve));

  async function cdp(method, params = {}) {
    const id = nextId;
    nextId += 1;
    ws.send(JSON.stringify({ id, method, params }));
    return await new Promise((resolve, reject) => {
      pending.set(id, { resolve, reject });
    });
  }

  return { cdp, close: () => ws.close() };
}

async function main() {
  await fs.access(path.join(webRoot, 'index.html')).catch(() => {
    throw new Error('build/web/index.html not found. Run `flutter build web` first.');
  });

  await fs.rm(automationDir, { recursive: true, force: true });
  await fs.rm(legacyOutDir, { recursive: true, force: true });
  await fs.mkdir(outDir, { recursive: true });
  await fs.mkdir(legacyOutDir, { recursive: true });
  await fs.rm(chromeProfile, { recursive: true, force: true });
  await fs.rm(appStateFile, { force: true });

  const server = spawnProcess('python3', [
    '-m',
    'http.server',
    String(webPort),
    '--bind',
    host,
  ], { cwd: webRoot });

  const chrome = spawnProcess(chromePath, [
    '--headless=new',
    `--remote-debugging-port=${cdpPort}`,
    `--user-data-dir=${chromeProfile}`,
    '--window-size=393,852',
    '--disable-gpu',
    '--no-first-run',
    '--no-default-browser-check',
    'about:blank',
  ]);

  let closeCdp = () => {};

  try {
    beginStep('bootstrap', '启动 Web/CDP 环境');
    await waitForHttp(`http://${host}:${webPort}`);
    await waitForHttp(`http://${host}:${cdpPort}/json/version`);
    const tab = await requestJson(
      `http://${host}:${cdpPort}/json/new?http://${host}:${webPort}`,
      'PUT',
    );
    const { cdp, close } = await connectCdp(tab.webSocketDebuggerUrl);
    closeCdp = close;

    await cdp('Page.enable');
    await cdp('Runtime.enable');
    await cdp('DOM.enable');
    await cdp('Accessibility.enable');
    await cdp('Input.setIgnoreInputEvents', { ignore: false });
    await cdp('Emulation.setDeviceMetricsOverride', {
      width: 393,
      height: 852,
      deviceScaleFactor: 1,
      mobile: false,
    });
    await cdp('Page.navigate', { url: `http://${host}:${webPort}/#/` });
    recordAction('wait', { description: '等待 Flutter Web 首屏加载', durationMs: 2500 });
    await delay(2500);
    finishStep();

    async function enableFlutterSemantics() {
      await cdp('Runtime.evaluate', {
        expression: `(() => {
          const e = Array.from(document.querySelectorAll('*'))
            .find((el) => (el.getAttribute('aria-label') || '')
              .includes('Enable accessibility'));
          if (e) e.click();
          return Boolean(e);
        })()`,
        returnByValue: true,
      });
      recordAction('wait', {
        description: '启用 Flutter Web semantics 并等待语义树稳定',
        durationMs: 500,
      });
      await delay(500);
    }

    async function axNodes() {
      return (await cdp('Accessibility.getFullAXTree')).nodes;
    }

    async function assertText(text) {
      const names = (await axNodes())
        .filter((item) => item.name?.value)
        .map((item) => item.name.value);
      const found = names.some((name) => name.includes(text));
      recordAction('assert-text', {
        text,
        source: 'Accessibility.getFullAXTree',
        found,
        status: found ? 'passed' : 'failed',
      });
      if (!found) {
        throw new Error(`Expected AX text was not found: ${text}`);
      }
    }

    async function tapSemantic(id, fallbackText) {
      const payload = await cdp('Runtime.evaluate', {
        expression: `(() => {
          const id = ${JSON.stringify(id)};
          const fallbackText = ${JSON.stringify(fallbackText)};
          const byId = document.querySelector(
            'flt-semantics[flt-semantics-identifier="' + id + '"]'
          );
          const byText = fallbackText
            ? Array.from(document.querySelectorAll('flt-semantics')).find((el) =>
                (el.innerText || '').includes(fallbackText)
              )
            : null;
          const el = byId || byText;
          if (!el) return { clicked: false };
          const rect = el.getBoundingClientRect();
          el.click();
          return {
            clicked: true,
            semanticId: id,
            fallbackText,
            clickMode: byId ? 'dom-click' : 'dom-click-text-fallback',
            role: el.getAttribute('role'),
            text: el.innerText,
            x: rect.left + rect.width / 2,
            y: rect.top + rect.height / 2
          };
        })()`,
        returnByValue: true,
      });
      const value = payload.result.value;
      recordAction('tap', {
        semanticId: id,
        fallbackText,
        clickMode: value.clickMode ?? 'missing',
        role: value.role,
        text: value.text,
        coordinates: value.clicked ? { x: value.x, y: value.y } : undefined,
        status: value.clicked ? 'passed' : 'failed',
      });
      if (!value.clicked) {
        throw new Error(`DOM semantic node not found: ${id}`);
      }
      await delay(850);
    }

    async function findAx(text, roles) {
      const nodes = await axNodes();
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
      if (!node) {
        const sample = nodes
          .filter((item) => item.name?.value)
          .slice(0, 80)
          .map((item) => `${item.role?.value}:${item.name.value}`)
          .join('\n');
        throw new Error(`AX node not found: ${roles.join('|')}:${text}\n${sample}`);
      }
      return node;
    }

    async function clickAx(text, roles) {
      const node = await findAx(text, roles);
      const box = await cdp('DOM.getBoxModel', {
        backendNodeId: node.backendDOMNodeId,
      });
      const q = box.model.border;
      const x = (q[0] + q[2] + q[4] + q[6]) / 4;
      const y = (q[1] + q[3] + q[5] + q[7]) / 4;
      await cdp('Input.dispatchMouseEvent', {
        type: 'mousePressed',
        x,
        y,
        button: 'left',
        clickCount: 1,
      });
      await cdp('Input.dispatchMouseEvent', {
        type: 'mouseReleased',
        x,
        y,
        button: 'left',
        clickCount: 1,
      });
      recordAction('tap', {
        text,
        clickMode: 'mouse-click',
        role: node.role?.value,
        coordinates: { x, y },
      });
      await delay(420);
    }

    async function screenshot(name) {
      await delay(550);
      const capture = await cdp('Page.captureScreenshot', {
        format: 'png',
        fromSurface: true,
      });
      const bytes = Buffer.from(capture.data, 'base64');
      const file = `${name}.png`;
      const screenshotPath = path.join(outDir, file);
      const legacyPath = path.join(legacyOutDir, file);
      await fs.writeFile(screenshotPath, bytes);
      await fs.writeFile(legacyPath, bytes);
      const relativePath = path.relative(root, screenshotPath);
      result.screenshots.push(relativePath);
      currentStep?.screenshots.push(relativePath);
      recordAction('screenshot', {
        name,
        path: relativePath,
        bytes: bytes.length,
      });
    }

    async function solveNumbers(total) {
      for (let value = 1; value <= total; value += 1) {
        await clickAx(String(value), ['button', 'StaticText']);
      }
      await delay(900);
    }

    async function solveLetters() {
      for (let code = 65; code <= 89; code += 1) {
        await clickAx(String.fromCharCode(code), ['button', 'StaticText']);
      }
      await delay(900);
    }

    async function solvePoem() {
      const poems = [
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
      const names = (await axNodes())
        .filter((item) => item.name?.value)
        .map((item) => item.name.value)
        .join('\n');
      const poem = poems.find(([title]) => names.includes(title));
      if (!poem) throw new Error('Poem title not found in AX tree.');
      for (const line of poem[1]) {
        await clickAx(line, ['button', 'StaticText']);
      }
      await delay(900);
      return poem[0];
    }

    beginStep('first-run', '首次启动进入首页');
    await enableFlutterSemantics();
    await assertText('儿童舒尔特方格');
    await screenshot('01_splash');
    await tapSemantic('splash.start', '开始体验');
    await assertText('今日训练');
    await screenshot('02_home_new');
    finishStep();

    beginStep('reopen-entry', '重新打开入口应跳过启动页');
    await cdp('Page.navigate', { url: `http://${host}:${webPort}/#/` });
    recordAction('wait', { description: '等待入口重新加载', durationMs: 1800 });
    await delay(1800);
    await enableFlutterSemantics();
    await screenshot('02b_reopen_home_skip_splash');
    const reopenedNames = (await axNodes())
      .filter((item) => item.name?.value)
      .map((item) => item.name.value)
      .join('\n');
    const splashVisible = reopenedNames.includes('开始体验');
    recordAction('assert-text-absent', {
      text: '开始体验',
      absent: !splashVisible,
      source: 'Accessibility.getFullAXTree',
      status: splashVisible ? 'failed' : 'passed',
    });
    if (splashVisible) {
      throw new Error('Splash was still visible after reopening the app entry route.');
    }
    finishStep();

    beginStep('baseline', '完成首次测评并回到首页');
    await tapSemantic('home.assessment.entry', '去测评');
    await assertText('为什么需要基线');
    await screenshot('03_baseline_intro');
    await tapSemantic('baseline.intro.start', '开始基线测评');
    await assertText('基线测评');
    await screenshot('04_baseline_3x3');
    await solveNumbers(9);
    await solveNumbers(16);
    await solveNumbers(25);
    await assertText('基线报告');
    await screenshot('05_baseline_report');
    await tapSemantic('baseline.report.home', '进入首页');
    await assertText('专注成长指数');
    await screenshot('06_home_with_baseline');
    finishStep();

    beginStep('number-training', '数字方格训练到结果和记录');
    await tapSemantic('home.trainingTypes.open', '选择全部');
    await assertText('选择训练类型');
    await screenshot('07_training_type_select');
    await tapSemantic('trainingType.number', '数字方格');
    await assertText('训练准备');
    await screenshot('08_prepare_number');
    await tapSemantic('training.prepare.start', '开始训练');
    await assertText('5×5 中级');
    await screenshot('09_training_number');
    await tapSemantic('training.pause', '暂停');
    await assertText('训练已暂停');
    await screenshot('10_pause_dialog');
    await tapSemantic('dialog.pause.end', '结束训练');
    await assertText('确定结束本局训练');
    await screenshot('11_exit_confirm');
    await tapSemantic('dialog.exit.cancel', '取消');
    await solveNumbers(25);
    await assertText('训练结果');
    await screenshot('12_result_number');
    await tapSemantic('result.records', '查看记录');
    await assertText('训练记录');
    await screenshot('13_record_number');
    finishStep();

    beginStep('letter-training', '字母方格训练到结果');
    await tapSemantic('bottom.home', '首页');
    await tapSemantic('home.trainingTypes.open', '选择全部');
    await tapSemantic('trainingType.letter', '字母方格');
    await assertText('训练准备');
    await screenshot('14_prepare_letter');
    await tapSemantic('training.prepare.start', '开始训练');
    await assertText('A-Y 进阶');
    await screenshot('15_training_letter');
    await solveLetters();
    await assertText('训练结果');
    await screenshot('16_result_letter');
    finishStep();

    beginStep('poem-training', '古诗排序训练到记录');
    await tapSemantic('result.home', '返回首页');
    await tapSemantic('home.trainingTypes.open', '选择全部');
    await tapSemantic('trainingType.poem', '古诗排序');
    await assertText('训练准备');
    await screenshot('17_prepare_poem');
    await tapSemantic('training.prepare.start', '开始训练');
    await assertText('请选择第 1 句');
    await screenshot('18_training_poem');
    const poemTitle = await solvePoem();
    result.poemTitle = poemTitle;
    await assertText('训练结果');
    await screenshot('19_result_poem');
    await tapSemantic('result.records', '查看记录');
    await assertText('训练记录');
    await screenshot('20_record_poem');
    finishStep();

    beginStep('profile', '打开我的页');
    await tapSemantic('bottom.profile', '我的');
    await assertText('我的');
    await screenshot('21_profile');
    finishStep();

    await writeResult('passed');
    console.log(JSON.stringify({
      status: 'passed',
      screenshotCount: result.screenshots.length,
      poemTitle: result.poemTitle,
      resultPath,
      outDir,
    }, null, 2));
  } catch (error) {
    if (currentStep) {
      recordAction('error', {
        message: error.message,
        status: 'failed',
      });
      finishStep('failed');
    }
    result.error = error.stack || error.message;
    await writeResult('failed');
    throw error;
  } finally {
    closeCdp();
    server.kill('SIGTERM');
    chrome.kill('SIGTERM');
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
