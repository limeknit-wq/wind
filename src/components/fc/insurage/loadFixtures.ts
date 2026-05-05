/**
 * __fixtures__/{name}/health.json + contract.json + profile.json 동적 로더 — **개발 환경 전용**.
 *
 * 픽스처는 사람별 폴더로 분리:
 *   __fixtures__/jongwan/health.json
 *   __fixtures__/jongwan/contract.json
 *   __fixtures__/jongwan/profile.json
 *   __fixtures__/{otherPerson}/...
 *
 * 개인정보 보호:
 *  - `import(...)`에 `@vite-ignore` 코멘트 붙여 vite 정적 분석 우회 → prod 번들 제외
 *  - `import.meta.env.DEV` 가드 추가
 *  - `.gitignore`에서 픽스처 디렉터리 모든 JSON 차단됨
 */

import type { HealthCheckupData, ContractInfoData, HealthAgeData } from '../../../api/codef';

export interface FixtureProfile {
  name: string;
  gender: '남' | '여';
  /** YYYYMMDD */
  birthDate: string;
  label: string;
}

export interface FixtureBundle {
  profile: FixtureProfile;
  health: HealthCheckupData;
  contract: ContractInfoData;
  /** NHIS 공식 건강나이 (선택 — 파일 없으면 undefined) */
  healthAge?: HealthAgeData;
}

const FIXTURE_BASE = '/src/components/fc/insurage/__fixtures__';

/**
 * 사용 가능한 픽스처 사람 목록.
 * 새 사람 추가 시 이 배열에 폴더명을 추가.
 */
export const AVAILABLE_FIXTURES = ['jongwan', 'second'] as const;

const cache = new Map<string, FixtureBundle>();

async function importJson<T>(path: string): Promise<T> {
  const mod = await import(/* @vite-ignore */ path);
  return (mod.default ?? mod) as T;
}

export async function loadFixtureFor(name: string): Promise<FixtureBundle> {
  if (!import.meta.env.DEV) {
    throw new Error('픽스처 로더는 개발 환경(vite dev)에서만 사용 가능합니다.');
  }
  const cached = cache.get(name);
  if (cached) return cached;

  try {
    const base = `${FIXTURE_BASE}/${name}`;
    const [profile, health, contract] = await Promise.all([
      importJson<FixtureProfile>(`${base}/profile.json`),
      importJson<HealthCheckupData>(`${base}/health.json`),
      importJson<ContractInfoData>(`${base}/contract.json`),
    ]);
    // health-age는 옵션 (있으면 로드, 없으면 undefined)
    let healthAge: HealthAgeData | undefined;
    try {
      healthAge = await importJson<HealthAgeData>(`${base}/health-age.json`);
    } catch {
      // 파일 없음 — OK
    }
    const bundle = { profile, health, contract, healthAge };
    cache.set(name, bundle);
    return bundle;
  } catch (e) {
    throw new Error(
      `픽스처 '${name}' 로드 실패. ` +
        `${FIXTURE_BASE}/${name}/ 안에 health.json, contract.json, profile.json 이 있는지 확인해주세요. ` +
        `(원인: ${e instanceof Error ? e.message : String(e)})`,
    );
  }
}

export function hasFixtures(): boolean {
  return !!import.meta.env.DEV;
}
