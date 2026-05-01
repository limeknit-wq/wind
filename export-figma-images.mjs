import { writeFileSync } from 'fs';
import { randomUUID } from 'crypto';

const WS_URL = 'ws://localhost:3055';
const CHANNEL = 'plpbqiy4';

// 화면 표시 모드 미리보기 이미지
const NODES = [
  { nodeId: '411:13338', filename: 'public/settings/preview-dark.png', label: '다크 모드 미리보기' },
  { nodeId: '411:13327', filename: 'public/settings/preview-light.png', label: '라이트 모드 미리보기' },
];

const pendingRequests = new Map();
const ws = new WebSocket(WS_URL);

ws.addEventListener('open', async () => {
  console.log('Connected to WebSocket');
  const joinId = randomUUID();
  ws.send(JSON.stringify({ id: joinId, type: 'join', channel: CHANNEL }));
  await new Promise(r => setTimeout(r, 1500));

  let success = 0, fail = 0;
  for (const node of NODES) {
    try {
      console.log(`Exporting ${node.label} (${node.nodeId})...`);
      const result = await exportNode(node.nodeId);
      const imageData = result.imageData || result.result?.imageData;
      if (imageData) {
        const buffer = Buffer.from(imageData, 'base64');
        writeFileSync(node.filename, buffer);
        console.log(`  ✓ ${node.filename} (${buffer.length} bytes)`);
        success++;
      } else {
        console.log(`  ✗ No imageData. Keys: ${Object.keys(result)}`);
        fail++;
      }
    } catch (e) {
      console.error(`  ✗ Error: ${e.message}`);
      fail++;
    }
  }

  console.log(`\nDone: ${success} succeeded, ${fail} failed`);
  ws.close();
  process.exit(0);
});

ws.addEventListener('message', (event) => {
  try {
    const raw = typeof event.data === 'string' ? event.data : event.data.toString();
    const data = JSON.parse(raw);
    const msg = data.message || data;
    const id = msg.id || msg.commandId;
    if (pendingRequests.has(id)) {
      pendingRequests.get(id)(msg);
      pendingRequests.delete(id);
    }
  } catch (e) { /* ignore */ }
});

ws.addEventListener('error', (e) => {
  console.error('WebSocket error:', e.message || e);
  process.exit(1);
});

function exportNode(nodeId) {
  return new Promise((resolve, reject) => {
    const id = randomUUID();
    const timeout = setTimeout(() => {
      pendingRequests.delete(id);
      reject(new Error(`Timeout for ${nodeId}`));
    }, 30000);
    pendingRequests.set(id, (msg) => {
      clearTimeout(timeout);
      resolve(msg);
    });
    ws.send(JSON.stringify({
      id,
      type: 'message',
      channel: CHANNEL,
      message: {
        id,
        command: 'export_node_as_image',
        params: { nodeId, format: 'PNG', scale: 2, commandId: id }
      }
    }));
  });
}
