/**
 * 인슈에이지 "한장 보장 현황" 38담보 매트릭스 정의 + 가입금액 산출 룰.
 *
 * 권장금액(recommendAmount)은 의도적으로 비워둠 — 5단계(추천 로직)에서
 * PDF 본문 룰을 표로 추출해 채울 예정. 지금은 표 구조와 자기 가입금액만.
 *
 * 매핑 룰은 `match` 함수에 포함된 키워드/제외 키워드 기반.
 * 보장명이 다양해서(예: "상해사망(단체)", "상해사망담보") 부분일치로 처리.
 * 정밀하지 않을 수 있음 → 5단계에서 보강.
 */

import type { Coverage, InsuranceContract } from '../../../types/insurance_report';
import { isHoldingDisplayed, isContractForCustomer } from './mapper';

export interface MatrixRow {
  /** 카테고리 — "사망" / "장해·간병" / "암" / ... */
  category: string;
  /** 보장 항목명 — "상해사망" / "일반암진단비" / ... */
  name: string;
  /** 첫 행 여부 — 카테고리 라벨 표시 결정용 */
  isFirstOfCategory?: boolean;
  /** 매핑 키워드 — coverage.name이 모든 키워드를 포함해야 매치 */
  include: string[];
  /** 제외 키워드 — 하나라도 포함되면 제외 */
  exclude?: string[];
}

const MATRIX_DEFINITION: Array<Omit<MatrixRow, 'isFirstOfCategory'>> = [
  // 사망
  { category: '사망',     name: '상해사망',           include: ['상해사망'] },
  { category: '사망',     name: '질병사망',           include: ['질병사망'] },

  // 장해·간병
  { category: '장해·간병', name: '장기간병1~4급',      include: ['장기간병', '1~4'] },
  { category: '장해·간병', name: '장기간병1~3급',      include: ['장기간병', '1~3'] },
  { category: '장해·간병', name: '장기간병1~2급',      include: ['장기간병', '1~2'] },
  { category: '장해·간병', name: '장기간병1급',        include: ['장기간병1급'] },
  { category: '장해·간병', name: '상해후유장해',        include: ['상해후유장해'], exclude: ['50%', '80%'] },
  { category: '장해·간병', name: '질병후유장해',        include: ['질병후유장해'], exclude: ['50%', '80%'] },
  { category: '장해·간병', name: '상해50%이상후유장해', include: ['상해', '50%', '후유장해'] },
  { category: '장해·간병', name: '질병80%이상후유장해', include: ['질병', '80%', '후유장해'] },

  // 암
  { category: '암',       name: '소액암진단비',        include: ['소액암'] },
  { category: '암',       name: '일반암진단비',        include: ['암진단'], exclude: ['소액', '고액', '유사'] },
  { category: '암',       name: '고액암진단비',        include: ['고액암'] },
  { category: '암',       name: '암수술비',            include: ['암수술'] },
  { category: '암',       name: '고액(표적)항암치료비', include: ['표적'] },
  { category: '암',       name: '항암방사선약물치료비', include: ['항암방사선'] },

  // 뇌
  { category: '뇌',       name: '뇌혈관질환진단비',    include: ['뇌혈관'], exclude: ['수술'] },
  { category: '뇌',       name: '뇌졸중진단비',        include: ['뇌졸중'] },
  { category: '뇌',       name: '뇌출혈진단비',        include: ['뇌출혈'] },
  { category: '뇌',       name: '뇌혈관질환수술',      include: ['뇌혈관', '수술'] },

  // 심장
  { category: '심장',     name: '허혈성심장질환진단비', include: ['허혈'], exclude: ['수술'] },
  { category: '심장',     name: '급성심근경색증진단비', include: ['급성심근경색'] },
  { category: '심장',     name: '허혈성심장질환수술',   include: ['허혈', '수술'] },

  // 의료비 (실손)
  { category: '의료비',   name: '상해입원의료비',      include: ['상해입원'], exclude: ['일당'] },
  { category: '의료비',   name: '상해통원의료비',      include: ['상해통원'] },
  { category: '의료비',   name: '질병입원의료비',      include: ['질병입원'], exclude: ['일당'] },
  { category: '의료비',   name: '질병통원의료비',      include: ['질병통원'] },

  // 입원비 (일당)
  { category: '입원비',   name: '상해입원일당',        include: ['상해입원일당'] },
  { category: '입원비',   name: '질병입원일당',        include: ['질병입원일당'] },

  // 수술비
  { category: '수술비',   name: '상해수술',            include: ['상해수술'], exclude: ['종', '일당', '입원'] },
  { category: '수술비',   name: '질병수술',            include: ['질병수술'], exclude: ['종', '특정'] },
  { category: '수술비',   name: '상해종수술',          include: ['상해종수술'] },
  { category: '수술비',   name: '질병종수술',          include: ['질병종수술'] },
  { category: '수술비',   name: '특정질병수술',        include: ['특정', '수술'] },

  // 운전자
  { category: '운전자',   name: '변호사선임비용',      include: ['변호사'] },
  { category: '운전자',   name: '교통사고처리지원금',   include: ['교통사고처리'] },
  { category: '운전자',   name: '자동차부상치료비',     include: ['자동차부상'] },
  { category: '운전자',   name: '형사합의지원금',      include: ['형사'] },
  { category: '운전자',   name: '방어비용',            include: ['방어'] },

  // 주택/생활
  { category: '주택/생활', name: '화재',                include: ['화재'] },
  { category: '주택/생활', name: '일상생활배상책임',     include: ['일상생활배상'] },
  { category: '주택/생활', name: '치매진단',            include: ['치매진단'] },
];

/** 표시용 매트릭스 (isFirstOfCategory 자동 부착) */
export const COVERAGE_MATRIX: MatrixRow[] = (() => {
  const result: MatrixRow[] = [];
  let prevCategory = '';
  for (const def of MATRIX_DEFINITION) {
    result.push({ ...def, isFirstOfCategory: def.category !== prevCategory });
    prevCategory = def.category;
  }
  return result;
})();

/**
 * 보장명 정규화:
 *  - 괄호 안 부연(`(유사암제외)`, `(건강고지형)` 등) 제거 — 본 이름에만 매칭
 *  - 공백 제거
 *  - `유사암` → `소액암` 별칭 통합 (보험사별 표기가 갈리지만 동일 개념)
 *  - 대괄호 마크업(`[갱신형]`) 제거
 */
function normalizeName(s: string): string {
  return s
    .replace(/\[[^\]]*\]/g, '')
    .replace(/\([^)]*\)/g, '')
    .replace(/\s+/g, '')
    .replace(/유사암/g, '소액암');
}

function matches(coverageName: string, row: MatrixRow): boolean {
  const name = normalizeName(coverageName);
  for (const inc of row.include) {
    if (!name.includes(inc.replace(/\s+/g, ''))) return false;
  }
  for (const exc of row.exclude ?? []) {
    if (name.includes(exc.replace(/\s+/g, ''))) return false;
  }
  return true;
}

/**
 * 보유 정상 계약(매월/일시납)의 보장만 합산 — 자동차는 보장분석 대상 외라 제외.
 * customerName이 주어지면:
 *  - 본인이 피보험자인 계약만 포함 (자녀/타인 계약 제외)
 *  - 보장 레벨에서 본인 외 피보험자 보장은 합산 제외
 */
export function computeJoinedAmounts(
  contracts: InsuranceContract[],
  customerName?: string,
): Map<string, number> {
  const result = new Map<string, number>();
  const sources: Coverage[] = [];
  for (const c of contracts) {
    if (!isHoldingDisplayed(c)) continue;
    if (customerName && !isContractForCustomer(c, customerName)) continue;
    for (const cv of c.coverages) {
      // 보장 레벨에서도 피보험자 일치하는 보장만 합산 (혼합 계약 대응)
      if (customerName && cv.insuredPerson && cv.insuredPerson !== customerName) continue;
      sources.push(cv);
    }
  }
  for (const cv of sources) {
    if (!cv.name) continue;
    if (typeof cv.amount !== 'number') continue;
    for (const row of COVERAGE_MATRIX) {
      if (matches(cv.name, row)) {
        const key = matrixKey(row);
        result.set(key, (result.get(key) ?? 0) + cv.amount);
        break; // 첫 매칭만 (중복 카운트 방지)
      }
    }
  }
  return result;
}

export function matrixKey(row: MatrixRow): string {
  return `${row.category}::${row.name}`;
}
