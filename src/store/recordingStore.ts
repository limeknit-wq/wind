import { useSyncExternalStore } from 'react';
import { Mp3Encoder } from '@breezystack/lamejs';
import { plannerApi } from '../api/100_planner';

/**
 * 전역 상담 녹음 store (싱글톤).
 *
 * React 트리 바깥에서 MediaRecorder 대신 Web Audio + 실시간 MP3 인코딩을 보관한다.
 * 라우트(페이지)가 바뀌어도 이 store 는 사라지지 않으므로 녹음이 끊기지 않는다.
 * FC 가 고객을 만나 상담하는 동안 앱 안의 어느 화면을 오가도 녹음이 유지되는 것이 핵심.
 *
 * 종료 시:
 *   1) MP3 Blob 으로 마무리 (32kbps mono → 40분 ≈ 10MB, 음성탭 20MB 제한 내)
 *   2) 기존 음성탭 업로드 엔드포인트(`POST /v1/fc/customers/{id}/voices`)로 전송
 *   3) 곧바로 AI 분석(analyze) 트리거 → 결과는 해당 고객 음성탭에 표시
 *
 * webm/opus 대신 MP3 로 인코딩하는 이유: Gemini 가 webm 을 공식 지원하지 않고,
 * 백엔드는 이미 `.mp3`(audio/mpeg)를 완전 지원하므로 백엔드 변경 0건으로 동작.
 */

export type RecordingStatus =
  | 'idle'
  | 'recording'
  | 'paused'
  | 'finalizing'
  | 'done'
  | 'error';

export interface RecordingTarget {
  customerId: number;
  customerName: string;
}

export interface RecordingSnapshot {
  status: RecordingStatus;
  target: RecordingTarget | null;
  elapsedSec: number;
  /** 종료·분석까지 마친 결과 (음성탭으로 이동용) */
  result: { customerId: number; voiceId: number } | null;
  errorMessage: string | null;
}

const MP3_BITRATE_KBPS = 32; // mono 상담 녹음용 — 용량 억제 (옵션 a)
// lamejs(@breezystack/lamejs)는 48000Hz 입력을 깨뜨려 무음 파일을 만든다(44100/16000은 정상).
// macOS 기본 AudioContext 가 48000Hz 라 여기 걸린다. 음성 인식엔 16kHz 로 충분하고
// Gemini 도 어차피 16kHz 로 다운샘플하므로, 인코더는 항상 16000Hz(lamejs-safe)로 고정한다.
const MP3_SAMPLE_RATE = 16000;

let listeners: Array<() => void> = [];

let snapshot: RecordingSnapshot = {
  status: 'idle',
  target: null,
  elapsedSec: 0,
  result: null,
  errorMessage: null,
};

// ── React 트리 바깥 내부 상태 (스냅샷에 포함하지 않음) ──
let stream: MediaStream | null = null;
let audioContext: AudioContext | null = null;
let sourceNode: MediaStreamAudioSourceNode | null = null;
let processorNode: ScriptProcessorNode | null = null;
let silentGain: GainNode | null = null;
let encoder: InstanceType<typeof Mp3Encoder> | null = null;
let mp3Chunks: Uint8Array[] = [];
let inputRate = MP3_SAMPLE_RATE; // 실제 AudioContext sampleRate (보통 16000, 폴백 시 44100/48000)
let resampleCarry = 0; // 청크 경계를 넘는 리샘플 위치 잔차
let isCapturing = false; // 일시정지 시 false → 인코딩 건너뜀
let accumulatedMs = 0; // 일시정지로 끊긴 구간들의 누적 녹음 시간
let segmentStartedAt = 0; // 현재 녹음 구간 시작 시각
let timerId: ReturnType<typeof setInterval> | null = null;

function notify() {
  listeners.forEach((l) => l());
}

function setState(patch: Partial<RecordingSnapshot>) {
  snapshot = { ...snapshot, ...patch };
  notify();
}

function currentElapsedMs(): number {
  const running = snapshot.status === 'recording' ? Date.now() - segmentStartedAt : 0;
  return accumulatedMs + running;
}

function startTimer() {
  stopTimer();
  timerId = setInterval(() => {
    setState({ elapsedSec: Math.floor(currentElapsedMs() / 1000) });
  }, 1000);
}

function stopTimer() {
  if (timerId != null) {
    clearInterval(timerId);
    timerId = null;
  }
}

function floatTo16BitPCM(input: Float32Array): Int16Array {
  const out = new Int16Array(input.length);
  for (let i = 0; i < input.length; i++) {
    const s = Math.max(-1, Math.min(1, input[i]));
    out[i] = s < 0 ? s * 0x8000 : s * 0x7fff;
  }
  return out;
}

/**
 * inputRate → MP3_SAMPLE_RATE 선형 리샘플 (스트리밍, 청크 경계 잔차 carry).
 * inputRate === MP3_SAMPLE_RATE 면 호출부에서 생략한다.
 */
function downsampleTo16k(input: Float32Array): Float32Array {
  const ratio = inputRate / MP3_SAMPLE_RATE;
  const out = new Float32Array(Math.ceil(input.length / ratio) + 1);
  let oi = 0;
  let pos = resampleCarry;
  for (; pos < input.length; pos += ratio) {
    const i = Math.floor(pos);
    const frac = pos - i;
    const a = input[i];
    const b = i + 1 < input.length ? input[i + 1] : input[i];
    out[oi++] = a + (b - a) * frac;
  }
  resampleCarry = pos - input.length; // 다음 청크 시작 오프셋
  return out.subarray(0, oi);
}

function teardownAudio() {
  stopTimer();
  isCapturing = false;
  if (processorNode) {
    processorNode.onaudioprocess = null;
    try {
      processorNode.disconnect();
    } catch {
      /* noop */
    }
    processorNode = null;
  }
  if (sourceNode) {
    try {
      sourceNode.disconnect();
    } catch {
      /* noop */
    }
    sourceNode = null;
  }
  if (silentGain) {
    try {
      silentGain.disconnect();
    } catch {
      /* noop */
    }
    silentGain = null;
  }
  if (audioContext) {
    void audioContext.close().catch(() => undefined);
    audioContext = null;
  }
  if (stream) {
    stream.getTracks().forEach((t) => t.stop());
    stream = null;
  }
}

function flushEncoder(): Blob {
  if (encoder) {
    const tail = encoder.flush();
    if (tail.length > 0) mp3Chunks.push(new Uint8Array(tail));
  }
  // BlobPart 타입을 위해 표준 ArrayBuffer 로 복사 (SharedArrayBuffer 회피)
  const parts = mp3Chunks.map((c) => {
    const copy = new Uint8Array(c.length);
    copy.set(c);
    return copy;
  });
  const blob = new Blob(parts, { type: 'audio/mpeg' });
  mp3Chunks = [];
  encoder = null;
  return blob;
}

function beforeUnloadGuard(e: BeforeUnloadEvent) {
  e.preventDefault();
  e.returnValue = '';
}

function pad2(n: number): string {
  return n < 10 ? `0${n}` : String(n);
}

function buildFileName(name: string): string {
  const d = new Date();
  const ts = `${d.getFullYear()}${pad2(d.getMonth() + 1)}${pad2(d.getDate())}_${pad2(d.getHours())}${pad2(d.getMinutes())}`;
  const safe = (name || '고객').replace(/[\\/:*?"<>|\s]+/g, '_').slice(0, 20);
  return `상담녹음_${safe}_${ts}.mp3`;
}

export const recordingStore = {
  subscribe(listener: () => void) {
    listeners = [...listeners, listener];
    return () => {
      listeners = listeners.filter((l) => l !== listener);
    };
  },

  getSnapshot(): RecordingSnapshot {
    return snapshot;
  },

  /** 현재 녹음/마무리 진행 중인지 (다른 고객 시작 차단용) */
  isBusy(): boolean {
    return (
      snapshot.status === 'recording' ||
      snapshot.status === 'paused' ||
      snapshot.status === 'finalizing'
    );
  },

  /** 녹음 시작 — 마이크 권한 요청 + Web Audio 파이프라인 구성. */
  async start(target: RecordingTarget): Promise<void> {
    if (recordingStore.isBusy()) {
      throw new Error('이미 녹음이 진행 중입니다. 먼저 현재 녹음을 종료하세요.');
    }
    let micStream: MediaStream;
    try {
      micStream = await navigator.mediaDevices.getUserMedia({
        audio: {
          channelCount: 1,
          echoCancellation: false,
          noiseSuppression: false,
          autoGainControl: true,
        },
        video: false,
      });
    } catch (err) {
      const msg =
        err instanceof DOMException && (err.name === 'NotAllowedError' || err.name === 'SecurityError')
          ? '마이크 권한이 거부되었습니다. 브라우저 주소창의 마이크 아이콘에서 허용해 주세요.'
          : '마이크를 사용할 수 없습니다. 다른 앱이 마이크를 쓰고 있지 않은지 확인해 주세요.';
      setState({ status: 'error', errorMessage: msg, target, result: null });
      throw new Error(msg);
    }

    try {
      const AudioCtx =
        window.AudioContext ||
        (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
      // 16kHz 로 컨텍스트를 요청 → 마이크가 자동 리샘플됨. 일부 브라우저는 옵션을 무시할 수 있음.
      let ctx: AudioContext;
      try {
        ctx = new AudioCtx({ sampleRate: MP3_SAMPLE_RATE });
      } catch {
        ctx = new AudioCtx();
      }
      void ctx.resume().catch(() => undefined); // Safari: suspended 상태로 시작될 수 있어 명시적 resume
      inputRate = ctx.sampleRate; // 16000 이상적, 폴백 시 44100/48000
      resampleCarry = 0;
      const enc = new Mp3Encoder(1, MP3_SAMPLE_RATE, MP3_BITRATE_KBPS); // 항상 lamejs-safe 16000
      const src = ctx.createMediaStreamSource(micStream);
      const processor = ctx.createScriptProcessor(4096, 1, 1);
      const gain = ctx.createGain();
      gain.gain.value = 0; // 마이크 소리를 스피커로 내보내지 않음 (피드백 방지)

      processor.onaudioprocess = (e: AudioProcessingEvent) => {
        if (!isCapturing || !encoder) return;
        const input = e.inputBuffer.getChannelData(0);
        const mono = inputRate === MP3_SAMPLE_RATE ? input : downsampleTo16k(input);
        const pcm = floatTo16BitPCM(mono);
        const buf = encoder.encodeBuffer(pcm);
        if (buf.length > 0) mp3Chunks.push(new Uint8Array(buf));
      };

      src.connect(processor);
      processor.connect(gain);
      gain.connect(ctx.destination);

      stream = micStream;
      audioContext = ctx;
      sourceNode = src;
      processorNode = processor;
      silentGain = gain;
      encoder = enc;
      mp3Chunks = [];
      accumulatedMs = 0;
      segmentStartedAt = Date.now();
      isCapturing = true;

      window.addEventListener('beforeunload', beforeUnloadGuard);
      startTimer();
      setState({ status: 'recording', target, elapsedSec: 0, result: null, errorMessage: null });
    } catch (err) {
      teardownAudio();
      const msg = err instanceof Error ? err.message : '녹음을 시작하지 못했습니다.';
      setState({ status: 'error', errorMessage: msg, target, result: null });
      throw new Error(msg);
    }
  },

  /** 일시정지 — 녹음 구간 누적 후 인코딩 중단. */
  pause() {
    if (snapshot.status !== 'recording') return;
    accumulatedMs += Date.now() - segmentStartedAt;
    isCapturing = false;
    stopTimer();
    setState({ status: 'paused', elapsedSec: Math.floor(accumulatedMs / 1000) });
  },

  /** 재개. */
  resume() {
    if (snapshot.status !== 'paused') return;
    segmentStartedAt = Date.now();
    isCapturing = true;
    startTimer();
    setState({ status: 'recording' });
  },

  /** 종료 → MP3 마무리 → 업로드 → AI 분석 트리거. */
  async stop(): Promise<void> {
    if (snapshot.status !== 'recording' && snapshot.status !== 'paused') return;
    const target = snapshot.target;
    if (snapshot.status === 'recording') {
      accumulatedMs += Date.now() - segmentStartedAt;
    }
    isCapturing = false;
    const durationSec = Math.max(1, Math.round(accumulatedMs / 1000));
    setState({ status: 'finalizing', elapsedSec: Math.floor(accumulatedMs / 1000) });
    window.removeEventListener('beforeunload', beforeUnloadGuard);

    let blob: Blob;
    try {
      blob = flushEncoder();
    } finally {
      teardownAudio();
    }

    if (!target) {
      setState({ status: 'error', errorMessage: '녹음 대상 고객 정보가 없습니다.' });
      return;
    }
    if (blob.size < 1024) {
      setState({ status: 'error', errorMessage: '녹음된 내용이 거의 없습니다. 다시 시도해 주세요.', target });
      return;
    }

    const file = new File([blob], buildFileName(target.customerName), { type: 'audio/mpeg' });
    try {
      const upRes = await plannerApi.customer.voice.upload(target.customerId, file, durationSec);
      const voiceId = (upRes.data as unknown as { id: number } | null)?.id;
      if (typeof voiceId !== 'number') {
        throw new Error('업로드 응답이 올바르지 않습니다.');
      }
      // 업로드 직후 AI 분석 자동 트리거 (결과는 음성탭에서 폴링으로 표시)
      try {
        await plannerApi.customer.voice.analyze(target.customerId, voiceId);
      } catch {
        /* 분석 트리거 실패해도 업로드는 성공 — 음성탭에서 수동 분석 가능 */
      }
      setState({
        status: 'done',
        target,
        result: { customerId: target.customerId, voiceId },
        errorMessage: null,
      });
    } catch (err) {
      const msg = err instanceof Error ? err.message : '업로드에 실패했습니다.';
      setState({ status: 'error', errorMessage: msg, target });
    }
  },

  /** 녹음 취소 — 업로드 없이 폐기. */
  cancel() {
    window.removeEventListener('beforeunload', beforeUnloadGuard);
    teardownAudio();
    flushEncoder(); // 인코더 정리 (결과 폐기)
    setState({ status: 'idle', target: null, elapsedSec: 0, result: null, errorMessage: null });
  },

  /** done/error 상태 바 닫기 → idle 로 리셋. */
  dismiss() {
    if (snapshot.status === 'done' || snapshot.status === 'error') {
      setState({ status: 'idle', target: null, elapsedSec: 0, result: null, errorMessage: null });
    }
  },
};

export function useRecording(): RecordingSnapshot {
  return useSyncExternalStore(recordingStore.subscribe, recordingStore.getSnapshot);
}

/** mm:ss 포맷 */
export function formatElapsed(sec: number): string {
  const m = Math.floor(sec / 60);
  const s = sec % 60;
  return `${m < 10 ? '0' : ''}${m}:${s < 10 ? '0' : ''}${s}`;
}
