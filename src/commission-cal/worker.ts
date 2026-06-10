import * as XLSX from 'xlsx';
import { identifyInsurance } from './fileUtils';
import { processInsurance } from './convertCommon';
import type { WorkerMessage, WorkerResponse } from './types';

function post(msg: WorkerResponse) {
  self.postMessage(msg);
}

function log(level: WorkerResponse['logLevel'], message: string) {
  post({ type: 'log', logLevel: level, message });
}

self.onmessage = (e: MessageEvent<WorkerMessage>) => {
  const { files } = e.data;

  try {
    const results: WorkerResponse['results'] = [];

    for (const file of files) {
      const config = identifyInsurance(file.name);
      if (!config) {
        log('warn', `[${file.name}] 보험사 매칭 실패 → 건너뜀`);
        continue;
      }

      log('info', `[${config.name}] 파싱 시작 (${file.name})`);

      const dataWb = XLSX.read(new Uint8Array(file.buffer), { type: 'array' });
      const { rows, outputWb } = processInsurance(dataWb, config);

      const outBuf = XLSX.write(outputWb, {
        type: 'array',
        bookType: 'xlsx',
      }) as ArrayBuffer;

      results.push({
        insuranceName: config.name,
        fileName: `output_${config.name}_시상.xlsx`,
        rowCount: rows.length,
        buffer: outBuf,
      });

      log('success', `[${config.name}] 완료 — ${rows.length}건 추출`);

      // 파일 단위 progress
      post({ type: 'progress', current: results.length, total: files.length,
        label: `${config.name} 완료` });
    }

    post({ type: 'result', results });
  } catch (err: any) {
    log('error', `처리 오류: ${err?.message || String(err)}`);
    post({ type: 'error', error: err?.message || String(err) });
  }
};
