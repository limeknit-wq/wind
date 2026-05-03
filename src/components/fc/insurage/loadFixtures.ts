/**
 * __fixtures__/health.json + contract.json 동적 로더 — **개발 환경 전용**.
 *
 * 픽스처 파일에는 실명·생년월일·검진/계약 등 개인정보가 들어있어
 * 절대 프로덕션 번들에 포함돼선 안 됨.
 *
 * 구현 노트:
 *  - `import.meta.glob`을 정적 패턴으로 쓰면 vite가 prod chunk를 emit해서
 *    개인정보가 CDN에 노출됨. → 절대 사용 금지.
 *  - 대신 `import(/* @vite-ignore *\/ ...)`로 vite의 정적 분석을 우회,
 *    dev 서버 fetch로만 동작하게 함. prod 번들엔 빈 dynamic import 코드만 남음.
 *  - 추가 가드로 `import.meta.env.DEV` 확인.
 */

import type { HealthCheckupData, ContractInfoData } from '../../../api/codef';

const FIXTURE_BASE = '/src/components/fc/insurage/__fixtures__';

let cached: { health: HealthCheckupData; contract: ContractInfoData } | null = null;
let availabilityChecked: boolean | null = null;

async function loadFixture<T>(filename: string): Promise<T> {
  const path = `${FIXTURE_BASE}/${filename}`;
  const mod = await import(/* @vite-ignore */ path);
  return (mod.default ?? mod) as T;
}

export async function loadFixtures(): Promise<{
  health: HealthCheckupData;
  contract: ContractInfoData;
}> {
  if (!import.meta.env.DEV) {
    throw new Error('픽스처 로더는 개발 환경(vite dev)에서만 사용 가능합니다.');
  }
  if (cached) return cached;

  try {
    const [health, contract] = await Promise.all([
      loadFixture<HealthCheckupData>('health.json'),
      loadFixture<ContractInfoData>('contract.json'),
    ]);
    cached = { health, contract };
    return cached;
  } catch (e) {
    throw new Error(
      '픽스처 파일을 로드할 수 없습니다. ' +
        `${FIXTURE_BASE}/health.json 과 contract.json 을 확인해주세요. ` +
        `(원인: ${e instanceof Error ? e.message : String(e)})`,
    );
  }
}

/**
 * 동기 가용성 확인. dev 환경에서 픽스처 디렉터리에 파일이 있는지 사전 확인은 불가능하지만,
 * 일단 dev에서만 버튼을 노출하는 용도. 실제 부재 시엔 `loadFixtures()`가 throw.
 */
export function hasFixtures(): boolean {
  if (availabilityChecked != null) return availabilityChecked;
  availabilityChecked = !!import.meta.env.DEV;
  return availabilityChecked;
}
