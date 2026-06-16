import type { InsuranceConfig, ColConfig, SheetConfig, ExtractedRow } from '../types';
import { safeStr, safeNum, truncate10 } from '../convertCommon';

/* ── 헬퍼: 공통 base col 패턴 ── */

const BASE7: Pick<ColConfig, 'bonjeom_col' | 'fc_col' | 'saupdan_col' | 'bonbu_col' | 'jijeom_col' | 'code_col' | 'name_col'> = {
  bonjeom_col: 1, fc_col: 2, saupdan_col: 3, bonbu_col: 4, jijeom_col: 5, code_col: 6, name_col: 7,
};

function sheet(
  sheetName: string,
  headerRow: number,
  colConfig: ColConfig,
  opts: Partial<Omit<SheetConfig, 'sheetName' | 'headerRow' | 'colConfig'>> = {},
): SheetConfig {
  return { sheetName, headerRow, colConfig, ...opts };
}

/* ────────────────────────────────────
   생보 (20개사)
   ──────────────────────────────────── */

const samsung: InsuranceConfig = {
  name: '삼성생명',
  fileKeywords: ['삼성생명'],
  sheets: [
    sheet('시상', 4, { ...BASE7, bonbu_col: 4, jijeom_col: 12, cert_col: 17, date_col: 19, product_col: 18, contractor_col: 28, premium_col: 23 }, { 지급회차: 1, 상태: '신규' }),
    sheet('13회_시상', 4, { ...BASE7, bonbu_col: 4, jijeom_col: 12, cert_col: 17, date_col: 19, product_col: 18, contractor_col: 30, premium_col: 23, round_col: 40 }, { 지급회차: 13, 상태: '정상' }),
    sheet('환수', 4, { ...BASE7, cert_col: 13, date_col: 15, product_col: 14, premium_col: 20, status_col: 18, round_col: 19 }, { 상태: '환수' }),
    sheet('13회_환수', 4, { ...BASE7, cert_col: 13, date_col: 15, product_col: 14, premium_col: 20, status_col: 18, round_col: 19 }, { 상태: '환수' }),
    sheet('재정산', 4, { ...BASE7, bonbu_col: 4, jijeom_col: 12, cert_col: 17, date_col: 19, product_col: 18, contractor_col: 30 }, { 상태: '재정산' }),
    sheet('기타', 4, { ...BASE7, jijeom_col: 11 }, { 상태: '기타' }),
    sheet('FC본사선지급시상', 4, { ...BASE7, bonbu_col: 4, jijeom_col: 12, cert_col: 17, date_col: 19, product_col: 18, contractor_col: 28, premium_col: 23 }, { 상태: 'FC본사선지급' }),
    sheet('FC본사선지급시상_환수', 4, { ...BASE7, cert_col: 22, date_col: 23, product_col: 27, premium_col: 38, status_col: 34, round_col: 35 }, { 상태: '환수' }),
  ],
};

const ibk: InsuranceConfig = {
  name: 'IBK연금보험',
  fileKeywords: ['IBK연금보험', 'IBK'],
  sheets: [
    sheet('지급 (익월)', 4, { ...BASE7, cert_col: 13, date_col: 14, product_col: 20, premium_col: 15 }, { 지급회차: 1, 상태: '신규' }),
    sheet('환수 (익월)', 5, { ...BASE7, cert_col: 13, date_col: 14, product_col: 20, premium_col: 15, round_col: 22 }, { 상태: '환수' }),
  ],
};

const kbLife: InsuranceConfig = {
  name: 'KB라이프',
  fileKeywords: ['KB라이프'],
  sheets: [
    sheet('KB라이프_시상', 3, { ...BASE7, cert_col: 17, date_col: 16, product_col: 19, premium_col: 20 }, { 지급회차: 1, 상태: '신규' }),
    sheet('KB라이프_13회차', 3, { ...BASE7, cert_col: 17, date_col: 16, product_col: 19, premium_col: 20 }, { 지급회차: 13, 상태: '정상' }),
    sheet('KB라이프_환수', 3, { ...BASE7, cert_col: 17, date_col: 16, product_col: 19, premium_col: 20, status_col: 9, round_col: 23 }, { 상태: '환수' }),
    sheet('KB라이프_13회차환수', 3, { ...BASE7, cert_col: 17, date_col: 16, product_col: 19, premium_col: 20, status_col: 9, round_col: 23 }, { 상태: '환수' }),
  ],
};

const cardif: InsuranceConfig = {
  name: '카디프생명',
  fileKeywords: ['카디프생명', '카디프'],
  sheets: [
    sheet('지급', 3, { ...BASE7, cert_col: 17, date_col: 28, product_col: 19, status_col: 21, contractor_col: 26 }, { 지급회차: 1, 상태: '신규' }),
    sheet('환수', 3, { ...BASE7, cert_col: 17, date_col: 28, product_col: 19, status_col: 21, contractor_col: 26 }, { 상태: '환수' }),
  ],
};

const miraeasset: InsuranceConfig = {
  name: '미래에셋생명',
  fileKeywords: ['미래에셋생명', '미래에셋'],
  sheets: [
    sheet('미래에셋_시상', 3, { ...BASE7, cert_col: 8, product_col: 15, date_col: 23, premium_col: 25 }, { 지급회차: 1, 상태: '신규' }),
    sheet('미래에셋_13회,25회', 6, { ...BASE7, cert_col: 8, product_col: 15, date_col: 23, premium_col: 25 }, { 지급회차: 13, 상태: '정상' }),
    sheet('미래에셋_환수', 3, { ...BASE7, cert_col: 8, product_col: 15, date_col: 17, premium_col: 19, status_col: 28 }, { 상태: '환수' }),
    sheet('미래에셋_13회_환수', 3, { ...BASE7, cert_col: 8, product_col: 15, date_col: 17, premium_col: 19, status_col: 28 }, { 상태: '환수' }),
    sheet('FC본사선지급시상', 3, { ...BASE7, cert_col: 8, product_col: 15, date_col: 23, premium_col: 25 }, { 상태: 'FC본사선지급' }),
    sheet('FC본사선지급시상_환수', 3, { ...BASE7, cert_col: 21, date_col: 22, product_col: 26, premium_col: 37, status_col: 33, round_col: 34 }, { 상태: '환수' }),
  ],
};

const imLife: InsuranceConfig = {
  name: 'iM라이프',
  fileKeywords: ['iM라이프', 'iM'],
  sheets: [
    sheet('지급 (익월)', 4, { ...BASE7, cert_col: 10, date_col: 15, product_col: 12, premium_col: 16 }, { 지급회차: 1, 상태: '신규' }),
    sheet('지급 (2차년)', 4, { ...BASE7, cert_col: 10, product_col: 12, date_col: 18, premium_col: 19, status_col: 28 }, { 지급회차: 13, 상태: '정상' }),
    sheet('환수 (익월)', 5, { ...BASE7, cert_col: 9, product_col: 11, status_col: 13, premium_col: 16, date_col: 20 }, { 상태: '환수' }),
    sheet('환수 (2차년)', 5, { ...BASE7, cert_col: 9, product_col: 11, status_col: 13, premium_col: 16, date_col: 20 }, { 상태: '환수' }),
  ],
};

const chubb: InsuranceConfig = {
  name: '처브라이프',
  fileKeywords: ['처브라이프', '처브'],
  sheets: [
    sheet('지급 (익월)', 4, { ...BASE7, cert_col: 10, date_col: 11, product_col: 14 }, { 지급회차: 1, 상태: '신규' }),
    sheet('지급 (2차년)', 4, { ...BASE7, cert_col: 10, date_col: 11, product_col: 14 }, { 지급회차: 13, 상태: '정상' }),
    sheet('환수 (익월)', 5, { ...BASE7, cert_col: 12, date_col: 13, product_col: 14 }, { 상태: '환수' }),
    sheet('환수 (2차년)', 5, { ...BASE7, cert_col: 12, date_col: 13, product_col: 14 }, { 상태: '환수' }),
  ],
};

const kyobo: InsuranceConfig = {
  name: '교보생명',
  fileKeywords: ['교보생명'],
  sheets: [
    sheet('교보생명_시상', 5, { ...BASE7, cert_col: 19, date_col: 23, product_col: 20, contractor_col: 30, premium_col: 41 }, { 지급회차: 1, 상태: '신규' }),
    sheet('교보생명_13회차', 3, { ...BASE7, cert_col: 11, date_col: 16, product_col: 13, contractor_col: 20, premium_col: 26 }, { 지급회차: 13, 상태: '정상' }),
    sheet('교보생명_환수', 3, { ...BASE7, cert_col: 9, date_col: 28, product_col: 24, contractor_col: 25 }, { 상태: '환수' }),
    sheet('교보생명_13회차 환수', 3, { ...BASE7, cert_col: 9, date_col: 28, product_col: 24, contractor_col: 25 }, { 상태: '환수' }),
    sheet('기타', 3, { ...BASE7 }, {}),
  ],
};

const shinhan: InsuranceConfig = {
  name: '신한라이프',
  fileKeywords: ['신한라이프', '신한'],
  sheets: [
    sheet('익월_개별_지급', 4, { ...BASE7 }, { 지급회차: 1, 상태: '신규', 비고: '개별' }),
    sheet('익월지급', 4, { ...BASE7, cert_col: 13, date_col: 32, contractor_col: 37, premium_col: 49 }, { 지급회차: 1, 상태: '신규' }),
    sheet('13회지급', 4, { ...BASE7, cert_col: 13, date_col: 32, contractor_col: 37, premium_col: 49 }, { 지급회차: 13, 상태: '정상' }),
    sheet('13회_구간시상', 7, { ...BASE7 }, { 지급회차: 13, 상태: '정상', 비고: '구간시상' }),
    sheet('익월환수', 4, { ...BASE7, cert_col: 13, date_col: 32, contractor_col: 37, premium_col: 49 }, { 상태: '환수' }),
    sheet('13회환수', 4, { ...BASE7, cert_col: 13, date_col: 32, contractor_col: 37, premium_col: 49 }, { 상태: '환수' }),
    sheet('연속가동환수', 4, { ...BASE7, cert_col: 12, product_col: 26, date_col: 27, contractor_col: 32, premium_col: 46 }, { 상태: '환수', 비고: '연속가동환수' }),
    sheet('기타환수', 4, { ...BASE7, cert_col: 13, date_col: 32, contractor_col: 37, premium_col: 49 }, { 상태: '환수', 비고: '기타' }),
  ],
};

const kdb: InsuranceConfig = {
  name: 'KDB생명',
  fileKeywords: ['KDB생명', 'KDB'],
  sheets: [
    sheet('지급 (익월)', 4, { ...BASE7, cert_col: 23, date_col: 24, product_col: 21, contractor_col: 28, premium_col: 29 }, { 지급회차: 1, 상태: '신규' }),
    sheet('지급 (2차년)', 4, { ...BASE7, cert_col: 23, date_col: 24, product_col: 21, contractor_col: 28, premium_col: 29, round_col: 34 }, { 지급회차: 13, 상태: '정상' }),
    sheet('환수 (익월)', 5, { ...BASE7, cert_col: 16, date_col: 17, premium_col: 18, product_col: 32 }, { 상태: '환수' }),
    sheet('환수 (2차년)', 5, { ...BASE7, cert_col: 16, date_col: 17, premium_col: 18, product_col: 32, status_col: 24 }, { 상태: '환수' }),
    sheet('기타시상', 3, { ...BASE7, cert_col: 14, date_col: 15, premium_col: 17 }, { 비고: '기타' }),
    sheet('사업단개별', 3, { ...BASE7, cert_col: 12, premium_col: 15 }, { 비고: '사업단개별' }),
  ],
};

const abl: InsuranceConfig = {
  name: 'ABL생명',
  fileKeywords: ['ABL생명', 'ABL'],
  sheets: [
    sheet('시상', 4, { ...BASE7, cert_col: 14, date_col: 17, product_col: 15, premium_col: 20, contractor_col: 19 }, { 지급회차: 1, 상태: '신규' }),
    sheet('13회차(응당)', 3, { ...BASE7, cert_col: 14, date_col: 17, product_col: 15, premium_col: 21, contractor_col: 19 }, { 지급회차: 13, 상태: '정상' }),
    sheet('13회차(유예)', 3, { ...BASE7, cert_col: 14, date_col: 17, product_col: 15, premium_col: 21, contractor_col: 19 }, { 지급회차: 13, 상태: '정상', 비고: '유예' }),
    sheet('연계시상(건별)', 4, { ...BASE7, cert_col: 14, date_col: 17, product_col: 15, premium_col: 21, contractor_col: 19 }, { 비고: '연계시상' }),
    sheet('환수(익월)', 3, { ...BASE7, cert_col: 16, date_col: 18, product_col: 17, premium_col: 20, contractor_col: 19 }, { 상태: '환수' }),
    sheet('환수(13차월)', 4, { ...BASE7, cert_col: 16, date_col: 18, product_col: 17, premium_col: 20, contractor_col: 19 }, { 지급회차: 13, 상태: '환수' }),
    sheet('FC본사선지급시상', 4, { ...BASE7, cert_col: 16, date_col: 19, product_col: 17, premium_col: 22, contractor_col: 21 }, {}),
    sheet('FC본사선지급시상_환수', 3, { ...BASE7, cert_col: 23, date_col: 24, product_col: 28, premium_col: 39, status_col: 35, round_col: 36 }, { 상태: '환수' }),
  ],
};

/* 동양생명: FC시상금 = col22(월납초회보험료) x 4 재계산 - customExtract 사용 */
function dongyangCustomExtract(
  sheetName: string,
  headerRow: number,
  colConfig: ColConfig,
  insuranceName: string,
  opts: Partial<Omit<SheetConfig, 'sheetName' | 'headerRow' | 'colConfig'>> = {},
  recalcFc?: boolean,
): SheetConfig {
  if (!recalcFc) {
    return sheet(sheetName, headerRow, colConfig, opts);
  }
  return {
    sheetName,
    headerRow,
    colConfig,
    ...opts,
    customExtract: (rows, hRow, insName) => {
      const TARGET = '메가라이프';
      const result: ExtractedRow[] = [];
      for (let i = hRow; i < rows.length; i++) {
        const r = rows[i];
        if (!r) continue;
        const 사업단 = r[colConfig.saupdan_col - 1];
        if (!사업단 || String(사업단).trim() !== TARGET) continue;

        const bjCol = colConfig.bonjeom_col;
        const 본점시상Raw = bjCol == null ? 0 : safeNum(r[bjCol - 1]);
        const premiumRaw = colConfig.premium_col ? safeNum(r[colConfig.premium_col - 1]) : 0;
        const fc시상Raw = truncate10(premiumRaw * 4);
        if (본점시상Raw === 0 && fc시상Raw === 0) continue;

        const 본점시상 = truncate10(본점시상Raw);

        let 증권번호 = '';
        if (colConfig.cert_col) {
          const raw = safeStr(r[colConfig.cert_col - 1]);
          증권번호 = raw.replace(/-/g, '').replace(/^0+/, '');
        }

        const statusCol = colConfig.status_col;
        const row상태 = statusCol ? safeStr(r[statusCol - 1]) : '';

        result.push({
          사원코드_M: safeStr(r[colConfig.code_col - 1]),
          사원명: safeStr(r[colConfig.name_col - 1]),
          보험사: insName,
          증권번호,
          계약일자: colConfig.date_col ? safeStr(r[colConfig.date_col - 1]) : '',
          상품명: colConfig.product_col ? safeStr(r[colConfig.product_col - 1]) : '',
          보험료: premiumRaw,
          환산보험료: '',
          지급회차: opts.지급회차 ?? 1,
          지급수수료: fc시상Raw,
          계약자명: '',
          상품종류: opts.상품종류 ?? '장기',
          구분: opts.구분 ?? '시상(현금)',
          상태: statusCol && row상태 ? row상태 : (opts.상태 ?? '신규'),
          비고: opts.비고 ?? '',
          본부: safeStr(r[colConfig.bonbu_col - 1]),
          지점: safeStr(r[colConfig.jijeom_col - 1]),
          팀: '',
          본점시상,
          FC시상: fc시상Raw,
        });
      }
      return result;
    },
  };
}

const dongyang: InsuranceConfig = {
  name: '동양생명',
  fileKeywords: ['동양생명'],
  sheets: [
    dongyangCustomExtract('초년도 세부내역', 4, { ...BASE7, cert_col: 16, product_col: 18, date_col: 20, premium_col: 22 }, { 지급회차: 1, 상태: '신규' }, true),
    sheet('개별시상', 4, { ...BASE7 }, { 비고: '개별시상' }),
    dongyangCustomExtract('차년도 세부내역', 4, { ...BASE7, cert_col: 16, product_col: 47, date_col: 20, status_col: 34, premium_col: 22 }, { 지급회차: 13, 상태: '정상' }, true),
    sheet('치매연계', 4, { ...BASE7 }, { 비고: '치매연계' }),
    sheet('건강연계', 4, { ...BASE7 }, { 비고: '건강연계' }),
    sheet('환수_초년도', 4, { ...BASE7, cert_col: 15, product_col: 17, date_col: 20, status_col: 25 }, { 상태: '환수' }),
    sheet('환수_차년도', 4, { ...BASE7, cert_col: 17, product_col: 19, date_col: 21, status_col: 26 }, { 상태: '환수' }),
    sheet('연계시책_환수', 4, { ...BASE7, cert_col: 16, status_col: 21 }, { 상태: '환수', 비고: '연계시책환수' }),
    sheet('FC별', 4, { ...BASE7 }, { 비고: '물품차감' }),
  ],
};

const nonghyupLife: InsuranceConfig = {
  name: '농협생명',
  fileKeywords: ['농협생명'],
  sheets: [
    sheet('농협생명_사업단', 4, { ...BASE7, cert_col: 10, product_col: 24, premium_col: 29 }, { 비고: '사업단시상' }),
    sheet('농협생명_FC', 3, { ...BASE7, cert_col: 10, product_col: 24, premium_col: 29 }, {}),
    sheet('농협생명_환수', 3, { ...BASE7, cert_col: 10, product_col: 24 }, { 상태: '환수' }),
    sheet('농협생명_기타', 3, { ...BASE7 }, { 비고: '기타' }),
  ],
};

const metlife: InsuranceConfig = {
  name: '메트라이프생명',
  fileKeywords: ['메트라이프생명', '메트라이프'],
  sheets: [
    sheet('메트라이프_지급', 3, { ...BASE7, date_col: 16, cert_col: 18 }, { 지급회차: 1, 상태: '신규' }),
    sheet('메트라이프_환수', 4, { ...BASE7, date_col: 21, cert_col: 23, premium_col: 37 }, { 상태: '환수' }),
    sheet('메트라이프_개별시상', 3, { ...BASE7, date_col: 20, cert_col: 22 }, { 비고: '개별시상' }),
  ],
};

const dbLife: InsuranceConfig = {
  name: 'DB생명',
  fileKeywords: ['DB생명'],
  sheets: [
    sheet('시상', 4, { ...BASE7, name_col: 10, cert_col: 18, date_col: 19, product_col: 22, premium_col: 24 }, { 지급회차: 1, 상태: '신규' }),
    sheet('2차년_시상', 4, { ...BASE7, jijeom_col: 14, name_col: 10, cert_col: 18, date_col: 19, product_col: 22, premium_col: 24 }, { 지급회차: 13, 상태: '정상' }),
    sheet('환수', 4, { ...BASE7, name_col: 10, cert_col: 18, date_col: 19, product_col: 22, premium_col: 28 }, { 상태: '환수' }),
    sheet('2차년_환수', 4, { ...BASE7, jijeom_col: 14, name_col: 10, cert_col: 18, date_col: 19, product_col: 22 }, { 상태: '환수' }),
    sheet('고능률', 3, { ...BASE7, name_col: 9 }, { 비고: '고능률' }),
    sheet('FC본사선지급시상', 3, { ...BASE7, name_col: 10, cert_col: 18, date_col: 19, product_col: 22, premium_col: 24 }, {}),
    sheet('FC본사선지급시상_환수', 3, { ...BASE7, cert_col: 22, date_col: 23, product_col: 27, premium_col: 38, status_col: 34, round_col: 35 }, { 상태: '환수' }),
  ],
};

const hanaLife: InsuranceConfig = {
  name: '하나생명',
  fileKeywords: ['하나생명'],
  sheets: [
    sheet('시상', 4, { ...BASE7, cert_col: 20, date_col: 12, product_col: 22, premium_col: 29, contractor_col: 35 }, { 지급회차: 1, 상태: '신규' }),
    sheet('2차년_시상', 4, { ...BASE7, cert_col: 20, date_col: 12, product_col: 22, premium_col: 29, contractor_col: 35 }, { 지급회차: 13, 상태: '정상' }),
    sheet('환수', 4, { ...BASE7, cert_col: 20, date_col: 12, premium_col: 21, status_col: 24, product_col: 32, round_col: 30, contractor_col: 41 }, { 상태: '환수' }),
  ],
};

const heungkukLife: InsuranceConfig = {
  name: '흥국생명',
  fileKeywords: ['흥국생명'],
  sheets: [
    sheet('지급 (익월)', 4, { ...BASE7, cert_col: 10, date_col: 11, product_col: 27, premium_col: 25 }, { 지급회차: 1, 상태: '신규' }),
    sheet('지급 (2차년)', 4, { ...BASE7, cert_col: 10, date_col: 11, product_col: 26 }, { 지급회차: 13, 상태: '정상' }),
    sheet('FC_멤버십 연속가동&월간 연계_(24.12月)', 4, { ...BASE7, cert_col: 10, date_col: 21, product_col: 27 }, { 비고: '멤버십연계' }),
    sheet('환수 (익월)', 4, { ...BASE7, cert_col: 9, product_col: 11, date_col: 12, status_col: 14 }, { 상태: '환수' }),
    sheet('환수 (2차년) ①', 4, { ...BASE7, cert_col: 9, product_col: 11, date_col: 12, status_col: 14 }, { 지급회차: 13, 상태: '환수' }),
    sheet('환수 (2차년_~24.05月) ②', 4, { ...BASE7, cert_col: 10, date_col: 11 }, { 상태: '환수' }),
    sheet('환수 (차익거래환수)', 3, { ...BASE7, cert_col: 9, product_col: 11, date_col: 12 }, { 비고: '차익거래환수' }),
    sheet('흥국생명_FC본사선지급시상', 4, { ...BASE7, cert_col: 12, date_col: 13, product_col: 29 }, {}),
    sheet('흥국생명_FC본사선지급시상_환수', 3, { ...BASE7, cert_col: 22, date_col: 23, product_col: 27, premium_col: 38, status_col: 34, round_col: 35 }, { 상태: '환수' }),
  ],
};

const linaLife: InsuranceConfig = {
  name: '라이나생명',
  fileKeywords: ['라이나생명'],
  sheets: [
    sheet('라이나생명_사업단시상', 3, { ...BASE7, bonbu_col: 13, cert_col: 18, date_col: 9, premium_col: 28 }, { 비고: '사업단시상' }),
    sheet('라이나생명_FC시상', 3, { ...BASE7, bonbu_col: 13, cert_col: 18, date_col: 9, premium_col: 28 }, { 비고: 'FC시상' }),
    sheet('라이나생명_환수', 4, { ...BASE7, bonbu_col: 13, cert_col: 18, date_col: 9, status_col: 27 }, { 상태: '환수' }),
    sheet('본사FC추가시상', 4, { ...BASE7, bonbu_col: 13, cert_col: 18, date_col: 9 }, { 비고: '추가시상' }),
    sheet('기타_차익거래환수', 3, { ...BASE7 }, { 비고: '차익거래환수' }),
    sheet('FC본사선지급시상_환수', 3, { ...BASE7, cert_col: 22, date_col: 23, product_col: 27, premium_col: 39, status_col: 34, round_col: 35 }, { 상태: '환수' }),
  ],
};

const fubon: InsuranceConfig = {
  name: '푸본현대생명',
  fileKeywords: ['푸본현대생명', '푸본현대', '푸본'],
  sheets: [
    sheet('시상', 4, { ...BASE7, cert_col: 23, product_col: 25, premium_col: 27, contractor_col: 36, date_col: 37, status_col: 42 }, { 지급회차: 1, 상태: '신규' }),
    sheet('이벤트시상', 4, { ...BASE7, premium_col: 14 }, { 비고: '이벤트' }),
    sheet('환수', 4, { ...BASE7, cert_col: 23, product_col: 25, premium_col: 27, contractor_col: 36, date_col: 37, status_col: 45 }, { 상태: '환수' }),
  ],
};

const hanwhaLife: InsuranceConfig = {
  name: '한화생명',
  fileKeywords: ['한화생명'],
  sheets: [
    sheet('한화생명_익월시상', 4, { ...BASE7, bonjeom_col: 21, fc_col: 23, cert_col: 12, date_col: 13, product_col: 14, premium_col: 17 }, { 지급회차: 1, 상태: '신규' }),
    sheet('한화생명_차년도시상', 4, { ...BASE7, bonjeom_col: 22, fc_col: 24, cert_col: 12, date_col: 13, product_col: 14, premium_col: 17 }, { 지급회차: 13, 상태: '정상' }),
    sheet('한화생명_차년도시상_구간', 4, { ...BASE7 }, { 지급회차: 13, 상태: '정상', 비고: '구간시상' }),
    sheet('한화생명_환수', 7, { ...BASE7, cert_col: 12, date_col: 13, product_col: 14, premium_col: 18, round_col: 17, status_col: 15 }, { 상태: '환수' }),
    sheet('한화생명_추가시상', 4, { ...BASE7, cert_col: 14, product_col: 16, premium_col: 19 }, { 지급회차: 0, 상태: '추가시상', 비고: '추가시상' }),
    sheet('한화생명_기타', 3, { ...BASE7 }, { 비고: '차익거래환수' }),
  ],
};

/* ────────────────────────────────────
   손보 (13개사)
   ──────────────────────────────────── */

const hanaSonbo: InsuranceConfig = {
  name: '하나손보',
  fileKeywords: ['하나손보', '하나손해'],
  sheets: [
    sheet('익월시상', 5, { ...BASE7, cert_col: 9, product_col: 17 }, { 지급회차: 1, 상태: '신규' }),
    sheet('FC시상_2차년', 3, { ...BASE7 }, { 지급회차: 13, 상태: '정상' }),
    sheet('하나손보_FC시상_2차년도보장성', 4, { ...BASE7, cert_col: 10, product_col: 12 }, { 지급회차: 13, 상태: '정상', 비고: '보장성' }),
    sheet('FC시상_24.11~12월여행 현금선택', 5, { ...BASE7, cert_col: 12, product_col: 14 }, { 비고: '여행현금선택' }),
    sheet('환수', 4, { ...BASE7, cert_col: 9, product_col: 24, status_col: 14 }, { 상태: '환수' }),
    sheet('15차월_환수', 4, { ...BASE7, cert_col: 9, product_col: 24, status_col: 14 }, { 상태: '환수', 비고: '15차월' }),
    sheet('2307~08_금시상환수', 4, { ...BASE7, cert_col: 9, product_col: 17 }, { 상태: '환수', 비고: '금시상환수' }),
    sheet('24.4~5월여행시상_환수', 4, { ...BASE7, cert_col: 9, product_col: 24, status_col: 14 }, { 상태: '환수' }),
    sheet('차익거래환수', 4, { ...BASE7, cert_col: 11, product_col: 13 }, { 비고: '차익거래환수' }),
    sheet('사업단개별_메가라이프', 8, { ...BASE7, cert_col: 11, product_col: 13 }, { 비고: '사업단개별' }),
    sheet('사업단개별_환수', 3, { ...BASE7, cert_col: 9, product_col: 24, status_col: 14 }, { 상태: '환수', 비고: '사업단개별환수' }),
    sheet('FC본사선지급시상', 4, { ...BASE7, cert_col: 10, product_col: 18 }, {}),
    sheet('FC본서산서지급시상_환수', 4, { ...BASE7, cert_col: 22, date_col: 23, product_col: 27, premium_col: 38, round_col: 35 }, { 상태: '환수' }),
  ],
};

const kbSonbo: InsuranceConfig = {
  name: 'KB손보',
  fileKeywords: ['KB손보', 'KB손해'],
  sheets: [
    sheet('KB손보_사업단시상', 4, { ...BASE7, cert_col: 9, premium_col: 33 }, { 비고: '사업단시상' }),
    sheet('KB손보_FC시상', 6, { ...BASE7, cert_col: 9, premium_col: 33 }, {}),
    sheet('KB손보_환수', 4, { ...BASE7, cert_col: 16, product_col: 18, contractor_col: 25 }, { 상태: '환수' }),
    sheet('KB손보_2차년환수', 5, { ...BASE7, cert_col: 16, product_col: 18, contractor_col: 25, round_col: 13 }, { 지급회차: 13, 상태: '환수' }),
    sheet('KB손보_기타', 5, { ...BASE7, cert_col: 8, product_col: 14, contractor_col: 22 }, { 비고: '기타' }),
    sheet('KB손보_FC본사선지급시상', 3, { ...BASE7, cert_col: 9, premium_col: 33 }, {}),
    sheet('KB손보_FC본사선지급시상_환수', 3, { ...BASE7, cert_col: 22, date_col: 23, product_col: 27, premium_col: 38, round_col: 35 }, { 상태: '환수' }),
  ],
};

const aig: InsuranceConfig = {
  name: 'AIG손보',
  fileKeywords: ['AIG손보', 'AIG'],
  sheets: [
    sheet('사업단_지급 (익월)', 4, { ...BASE7, cert_col: 16, product_col: 18, contractor_col: 20 }, { 비고: '사업단시상' }),
    sheet('FC_지급 (익월)', 4, { ...BASE7 }, {}),
    sheet('일반보험_지급 (익월)', 3, { ...BASE7, product_col: 13, cert_col: 14, contractor_col: 25 }, { 비고: '일반보험' }),
    sheet('환수 (익월)', 5, { ...BASE7, cert_col: 19, product_col: 21, contractor_col: 23 }, { 상태: '환수' }),
    sheet('환수 (2차년)', 5, { ...BASE7, cert_col: 19, product_col: 21, contractor_col: 23, round_col: 13 }, { 지급회차: 13, 상태: '환수' }),
    sheet('FC본사선지급시상', 3, { ...BASE7, cert_col: 18, product_col: 20, contractor_col: 22 }, {}),
    sheet('FC본사선지급시상_환수', 3, { ...BASE7, cert_col: 23, date_col: 24, product_col: 28, premium_col: 39, round_col: 36 }, { 상태: '환수' }),
  ],
};

const lotte: InsuranceConfig = {
  name: '롯데손보',
  fileKeywords: ['롯데손보', '롯데손해'],
  sheets: [
    sheet('장기', 3, { ...BASE7, cert_col: 12, product_col: 14 }, { 상태: '신규' }),
    sheet('자동차', 3, { ...BASE7, cert_col: 13 }, { 비고: '자동차' }),
    sheet('2차년도_추가', 3, { ...BASE7, cert_col: 12, product_col: 14, round_col: 13 }, { 지급회차: 13, 상태: '정상' }),
    sheet('2차년도_L클럽', 3, { ...BASE7 }, { 비고: 'L클럽' }),
    sheet('기본', 3, { ...BASE7 }, { 비고: '기본' }),
    sheet('전략', 3, { ...BASE7 }, { 비고: '전략' }),
    sheet('연속가동', 3, { ...BASE7 }, { 비고: '연속가동' }),
    sheet('환수', 3, { ...BASE7, cert_col: 12 }, { 상태: '환수' }),
    sheet('2차년도환수', 3, { ...BASE7, cert_col: 12, round_col: 13 }, { 지급회차: 13, 상태: '환수' }),
    sheet('자동차_환수', 3, { ...BASE7, cert_col: 18 }, { 상태: '환수', 비고: '자동차환수' }),
    sheet('FC본사선지급시상', 4, { ...BASE7, cert_col: 14, product_col: 16 }, {}),
    sheet('FC본사선지급시상_환수', 4, { ...BASE7, cert_col: 23, date_col: 24, product_col: 28, premium_col: 39, round_col: 36 }, { 상태: '환수' }),
  ],
};

const heungkukFire: InsuranceConfig = {
  name: '흥국화재',
  fileKeywords: ['흥국화재'],
  sheets: [
    sheet('흥국화재_법인시상', 3, { ...BASE7, cert_col: 28, premium_col: 38 }, { 비고: '법인시상' }),
    sheet('흥국화재_FC시상', 3, { ...BASE7, cert_col: 28, premium_col: 38 }, { 비고: 'FC시상' }),
    sheet('흥국화재_환수', 4, { ...BASE7, cert_col: 19 }, { 상태: '환수' }),
    sheet('흥국화재_기타', 3, { ...BASE7 }, { 비고: '기타' }),
    sheet('흥국화재_FC본사선지급시상', 3, { ...BASE7, cert_col: 28, premium_col: 38 }, {}),
    sheet('흥국화재_FC본사선지급시상_환수', 3, { ...BASE7, cert_col: 22, date_col: 23, product_col: 27 }, { 상태: '환수' }),
  ],
};

const nonghyupSonbo: InsuranceConfig = {
  name: '농협손보',
  fileKeywords: ['농협손보', '농협손해'],
  sheets: [
    sheet('사업단_지급 (익월)', 4, { ...BASE7, product_col: 14, cert_col: 15 }, { 비고: '사업단시상' }),
    sheet('FC 인보험_지급 (익월)', 4, { ...BASE7 }, {}),
    sheet('FC 펫보험_지급 (익월)', 4, { ...BASE7, cert_col: 8 }, { 비고: '펫보험' }),
    sheet('FC 재물보험_지급 (익월)', 4, { ...BASE7, cert_col: 8 }, { 비고: '재물보험' }),
    sheet('FC_지급 (2차년)', 4, { ...BASE7 }, { 지급회차: 13 }),
    sheet('★ 사업단_재지급 (2차년도)', 4, { ...BASE7, cert_col: 9 }, { 지급회차: 13, 비고: '사업단재지급' }),
    sheet('재지급', 4, { ...BASE7, cert_col: 9 }, { 비고: '재지급' }),
    sheet('환수 (익월)', 5, { ...BASE7, cert_col: 9, date_col: 11, status_col: 14 }, { 상태: '환수' }),
    sheet('환수 (2차년)', 5, { ...BASE7, cert_col: 9, date_col: 11, status_col: 14 }, { 지급회차: 13, 상태: '환수' }),
    sheet('환수 (차익거래환수)', 5, { ...BASE7 }, { 상태: '환수', 비고: '차익거래환수' }),
    sheet('FC본사선지급시상', 4, { ...BASE7, cert_col: 17, product_col: 16 }, {}),
    sheet('FC본사선지급시상_환수', 5, { ...BASE7, cert_col: 23, date_col: 24, product_col: 28 }, { 상태: '환수' }),
  ],
};

const mgSonbo: InsuranceConfig = {
  name: 'MG손보',
  fileKeywords: ['MG손보', 'MG손해'],
  sheets: [
    sheet('법인시상', 3, { ...BASE7, cert_col: 28, premium_col: 47 }, { 비고: '법인' }),
    sheet('FC시상', 3, { ...BASE7, cert_col: 28, premium_col: 47 }, {}),
    sheet('일반', 3, { ...BASE7, cert_col: 15, premium_col: 47 }, { 비고: '일반' }),
    sheet('법인환수', 3, { ...BASE7, cert_col: 17, premium_col: 47 }, { 상태: '환수', 비고: '법인환수' }),
    sheet('FC시상환수', 3, { ...BASE7, cert_col: 17, premium_col: 47 }, { 상태: '환수' }),
    sheet('2차년연속가동시상', 3, { ...BASE7, premium_col: 47 }, { 비고: '연속가동' }),
    sheet('2차년MG멤버십', 3, { ...BASE7, premium_col: 47 }, { 비고: '멤버십' }),
    sheet('2차년_FC시상환수', 3, { ...BASE7, cert_col: 17, premium_col: 47 }, { 지급회차: 13, 상태: '환수' }),
    sheet('2차년전략상품', 3, { ...BASE7, premium_col: 47 }, { 비고: '전략상품' }),
    sheet('FC본사선지급시상', 3, { ...BASE7, cert_col: 28, premium_col: 47 }, {}),
    sheet('FC본사선지급시상_환수', 3, { ...BASE7, cert_col: 22, date_col: 23, product_col: 27, premium_col: 47 }, { 상태: '환수' }),
  ],
};

const dbSonbo: InsuranceConfig = {
  name: 'DB손보',
  fileKeywords: ['DB손보', 'DB손해'],
  sheets: [
    sheet('증권별시상금', 4, { ...BASE7, cert_col: 14, product_col: 16, date_col: 18, premium_col: 23 }, {}),
    sheet('대표시상환수명세', 4, { ...BASE7, cert_col: 10, product_col: 12, date_col: 14, premium_col: 19 }, { 상태: '환수', 비고: '대표환수' }),
    sheet('FC시상환수명세', 4, { ...BASE7, cert_col: 10, product_col: 12, date_col: 14, premium_col: 19 }, { 상태: '환수' }),
    sheet('시상품환수명세', 4, { ...BASE7, cert_col: 10, product_col: 12, date_col: 14 }, { 상태: '환수', 비고: '시상품환수' }),
    sheet('2차년_사업단개별시상', 4, { ...BASE7 }, { 지급회차: 13, 비고: '사업단개별' }),
    sheet('2차년_사업단개별시상2', 4, { ...BASE7 }, { 지급회차: 13, 비고: '사업단개별2' }),
    sheet('2차년_FC환수', 4, { ...BASE7, cert_col: 10, product_col: 12, date_col: 14 }, { 지급회차: 13, 상태: '환수' }),
    sheet('2차년_사업단개별_환수', 4, { ...BASE7 }, { 지급회차: 13, 상태: '환수', 비고: '사업단개별환수' }),
    sheet('2차년_23.06~23.07_연속가동FC', 4, { ...BASE7 }, { 지급회차: 13, 비고: '연속가동' }),
    sheet('2차년_25.01_주간가동 FC', 4, { ...BASE7 }, { 지급회차: 13, 비고: '주간가동' }),
    sheet('2차년_23.06~24.01_연속가동월간', 4, { ...BASE7 }, { 지급회차: 13, 비고: '연속가동월간' }),
    sheet('2차년_24.02_연속가동 월간', 4, { ...BASE7 }, { 지급회차: 13, 비고: '연속가동월간2' }),
    sheet('2차년_24.03~24.12_연속가동 FC', 4, { ...BASE7 }, { 지급회차: 13, 비고: '연속가동FC' }),
    sheet('2차년_25.01_연속가동 FC', 4, { ...BASE7 }, { 지급회차: 13, 비고: '연속가동FC2' }),
    sheet('2차년_25.02_연속가동 FC', 4, { ...BASE7 }, { 지급회차: 13, 비고: '연속가동FC3' }),
    sheet('2차년_25.01_주간가동 FC2', 4, { ...BASE7 }, { 지급회차: 13, 비고: '주간가동2' }),
    sheet('FC본사선지급시상', 3, { bonjeom_col: null, fc_col: 1, saupdan_col: 3, bonbu_col: 4, jijeom_col: 5, code_col: 6, name_col: 7, cert_col: 14, product_col: 16, date_col: 18, premium_col: 23 }, {}),
    sheet('FC본사선지급시상_환수', 3, { ...BASE7, cert_col: 22, date_col: 23, product_col: 27, premium_col: 38, status_col: 34, round_col: 35 }, { 상태: '환수' }),
  ],
};

const samsungFire: InsuranceConfig = {
  name: '삼성화재',
  fileKeywords: ['삼성화재'],
  sheets: [
    sheet('장기_건별', 4, { ...BASE7, cert_col: 24, product_col: 27, contractor_col: 28, date_col: 13, premium_col: 40 }, { premiumMultiplier: 1000 }),
    sheet('추가시상', 3, { ...BASE7 }, { 비고: '추가시상' }),
    sheet('사업단_상생추가', 4, { ...BASE7, cert_col: 25, product_col: 28, contractor_col: 29, date_col: 12 }, { 비고: '상생추가' }),
    sheet('주차별', 6, { ...BASE7 }, { 비고: '주차별' }),
    sheet('연속가동', 6, { ...BASE7 }, { 비고: '연속가동' }),
    sheet('신년맞이', 6, { ...BASE7 }, { 비고: '신년맞이' }),
    sheet('부활재지급', 4, { ...BASE7, cert_col: 26, contractor_col: 27 }, { 비고: '부활재지급' }),
    sheet('실효예정재지급', 4, { ...BASE7, cert_col: 20, product_col: 23, contractor_col: 25 }, { 비고: '실효예정재지급' }),
    sheet('미유지환수', 4, { ...BASE7, cert_col: 17, contractor_col: 19, status_col: 22 }, { 상태: '환수' }),
    sheet('감액환수', 4, { ...BASE7, cert_col: 10, product_col: 15, status_col: 30 }, { 상태: '환수', 비고: '감액환수' }),
    sheet('2차년환수', 4, { ...BASE7, cert_col: 10, product_col: 13, contractor_col: 14, date_col: 16, premium_col: 17 }, { 상태: '환수', 지급회차: 13, premiumMultiplier: 1000 }),
    sheet('차익거래환수', 4, { ...BASE7, cert_col: 9, product_col: 20 }, { 상태: '환수', 비고: '차익거래환수' }),
    sheet('일반시상', 3, { ...BASE7, cert_col: 13, product_col: 16, contractor_col: 15 }, { 비고: '일반시상' }),
    sheet('FC본사선지급시상', 3, { ...BASE7, cert_col: 26, product_col: 29, contractor_col: 30, date_col: 15, premium_col: 42 }, { premiumMultiplier: 1000 }),
    sheet('FC본사선지급시상_환수', 3, { ...BASE7, cert_col: 23, date_col: 24, product_col: 28, premium_col: 31 }, { 상태: '환수', premiumMultiplier: 1000 }),
  ],
};

const linaSonbo: InsuranceConfig = {
  name: '라이나손보',
  fileKeywords: ['라이나손보', '라이나손해'],
  sheets: [
    sheet('라이나손보_익월시상', 5, { ...BASE7, cert_col: 29, product_col: 31, contractor_col: 27, date_col: 26, premium_col: 36 }, {}),
    sheet('라이나손보_2차년시상', 5, { ...BASE7, cert_col: 29, product_col: 31, contractor_col: 27, date_col: 26, premium_col: 36 }, { 지급회차: 13 }),
    sheet('라이나손보_2차년(전상품)', 5, { ...BASE7 }, { 지급회차: 13, 비고: '전상품' }),
    sheet('라이나손보_2차년(전략상품)', 5, { ...BASE7 }, { 지급회차: 13, 비고: '전략상품' }),
    sheet('라이나손보_환수', 4, { ...BASE7, cert_col: 29, product_col: 31, contractor_col: 27, date_col: 26, premium_col: 36 }, { 상태: '환수' }),
    sheet('라이나손보_일반보험', 3, { ...BASE7, cert_col: 12, contractor_col: 20, premium_col: 15 }, { 비고: '일반보험' }),
    sheet('FC본사선지급시상', 5, { ...BASE7, cert_col: 30, product_col: 32, contractor_col: 28, date_col: 27, premium_col: 37 }, {}),
    sheet('FC본사선지급시상_환수', 4, { ...BASE7, cert_col: 22, date_col: 23, product_col: 27, premium_col: 30 }, { 상태: '환수' }),
  ],
};

const hanwhaSonbo: InsuranceConfig = {
  name: '한화손보',
  fileKeywords: ['한화손보', '한화손해'],
  sheets: [
    sheet('한화손보_법인시상', 3, { ...BASE7, cert_col: 15, product_col: 16, contractor_col: 17, date_col: 20, premium_col: 25 }, { 비고: '법인시상' }),
    sheet('한화손보_FC시상', 3, { ...BASE7, cert_col: 15, product_col: 16, contractor_col: 17, date_col: 20, premium_col: 25 }, {}),
    sheet('한화손보_환수', 3, { ...BASE7, cert_col: 14, product_col: 19, date_col: 15, premium_col: 22 }, { 상태: '환수' }),
    sheet('한화손보_2차년도환수', 6, { ...BASE7, cert_col: 14, product_col: 19, date_col: 15, premium_col: 21 }, { 지급회차: 13, 상태: '환수' }),
    sheet('한화손보_기타', 3, { ...BASE7, cert_col: 16, product_col: 15, contractor_col: 17, premium_col: 24 }, { 비고: '기타' }),
    sheet('한화손보_FC본사선지급시상', 3, { ...BASE7, cert_col: 15, product_col: 16, contractor_col: 17, date_col: 20, premium_col: 25 }, {}),
    sheet('한화손보_FC본사선지급시상_환수', 3, { ...BASE7, cert_col: 22, date_col: 23, product_col: 27, premium_col: 30 }, { 상태: '환수' }),
  ],
};

const meritz: InsuranceConfig = {
  name: '메리츠화재',
  fileKeywords: ['메리츠화재', '메리츠'],
  sheets: [
    sheet('대표시상', 3, { ...BASE7, cert_col: 14, date_col: 15, premium_col: 16 }, { 비고: '대표시상' }),
    sheet('메리츠화재_법인시상', 3, { ...BASE7, cert_col: 14, date_col: 15, premium_col: 16 }, { 비고: '법인시상' }),
    sheet('메리츠화재_FC시상', 4, { ...BASE7 }, {}),
    sheet('메리츠화재_일반보험', 3, { ...BASE7 }, { 비고: '일반보험' }),
    sheet('메리츠화재_법인환수', 3, { ...BASE7, cert_col: 12, product_col: 20, contractor_col: 21, date_col: 13, premium_col: 14 }, { 상태: '환수', 비고: '법인환수' }),
    sheet('메리츠화재_FC환수', 5, { ...BASE7 }, { 상태: '환수' }),
    sheet('메리츠화재_FC 13회 시상(주차)', 6, { ...BASE7 }, { 지급회차: 13, 비고: '주차' }),
    sheet('메리츠화재_2차년시상_환수', 5, { ...BASE7, cert_col: 14, date_col: 15, premium_col: 16 }, { 지급회차: 13, 상태: '환수' }),
    sheet('메리츠화재_차익거래환수', 6, { ...BASE7, cert_col: 15, date_col: 16, premium_col: 17 }, { 상태: '환수', 비고: '차익거래환수' }),
    sheet('메리츠화재_FC본사선지급시상', 3, { ...BASE7, cert_col: 14, date_col: 15, premium_col: 16 }, {}),
    sheet('메리츠화재_사업단개별시상', 3, { ...BASE7 }, { 비고: '사업단개별시상' }),
    sheet('메리츠화재_FC본사선지급시상_환수', 3, { ...BASE7, cert_col: 21, date_col: 22, product_col: 26, premium_col: 30 }, { 상태: '환수' }),
  ],
};

const hyundai: InsuranceConfig = {
  name: '현대해상',
  fileKeywords: ['현대해상'],
  sheets: [
    // 초년도 건별
    sheet('대표시상_건별', 4, { ...BASE7, cert_col: 22, date_col: 30, premium_col: 40 }, { 비고: '대표시상' }),
    sheet('설계사시상_건별', 4, { ...BASE7, cert_col: 22, date_col: 30, premium_col: 40 }, {}),
    sheet('펫보험', 4, { ...BASE7, cert_col: 22, date_col: 30, premium_col: 40 }, { 비고: '펫보험' }),
    sheet('재물보험', 4, { ...BASE7, cert_col: 22, date_col: 30, premium_col: 40 }, { 비고: '재물보험' }),
    sheet('단체보험', 4, { ...BASE7, cert_col: 22, date_col: 30, premium_col: 40 }, { 비고: '단체보험' }),
    // 환수
    sheet('계약환수건별(초년도)', 5, { ...BASE7, cert_col: 10, date_col: 13, premium_col: 17 }, { 상태: '환수' }),
    sheet('계약환수건별정정', 3, { ...BASE7, cert_col: 11, date_col: 14, premium_col: 18 }, { 상태: '환수', 비고: '환수정정' }),
    sheet('2차년도환수건별', 3, { ...BASE7, cert_col: 11, date_col: 14 }, { 상태: '환수', 지급회차: 13 }),
    // 2차년 건별 (증권번호 있음)
    sheet('2차년도_재물(건별)', 4, { ...BASE7, cert_col: 12 }, { 지급회차: 13, 비고: '재물' }),
    sheet('2차년도_재물_정정(건별)', 4, { ...BASE7, cert_col: 12 }, { 지급회차: 13, 비고: '재물정정' }),
    sheet('2차년도_어린이대리점(건별)', 4, { ...BASE7, cert_col: 12 }, { 지급회차: 13, 비고: '어린이대리점' }),
    sheet('2차년도_펫보험(건별)', 4, { ...BASE7, cert_col: 12 }, { 지급회차: 13, 비고: '펫보험' }),
    sheet('2차년도_기본인센(건별)', 4, { ...BASE7, cert_col: 12 }, { 지급회차: 13, 비고: '기본인센' }),
    // 2차년 합산 (증권번호 없음)
    sheet('2차년도_가동', 4, { ...BASE7 }, { 지급회차: 13, 비고: '가동' }),
    sheet('2차년도_연속', 4, { ...BASE7 }, { 지급회차: 13, 비고: '연속' }),
    sheet('2차년도_연속가동', 4, { ...BASE7 }, { 지급회차: 13, 비고: '연속가동' }),
    sheet('2차년도_주력보종', 4, { ...BASE7 }, { 지급회차: 13, 비고: '주력보종' }),
    sheet('2차년도_조기참여', 4, { ...BASE7 }, { 지급회차: 13, 비고: '조기참여' }),
    sheet('2차년도_금시상', 4, { ...BASE7 }, { 지급회차: 13, 비고: '금시상' }),
    sheet('2차년도_주력연속', 4, { ...BASE7 }, { 지급회차: 13, 비고: '주력연속' }),
    sheet('2차년도_하이클래스', 4, { ...BASE7 }, { 지급회차: 13, 비고: '하이클래스' }),
    // FC본사선지급
    sheet('FC본사선지급시상', 4, { ...BASE7, cert_col: 24, date_col: 32, premium_col: 42 }, {}),
    sheet('FC본사선지급시상_환수', 4, { ...BASE7, cert_col: 23, date_col: 24, product_col: 28, premium_col: 31 }, { 상태: '환수' }),
  ],
};

/* ── 전체 config 목록 ── */

export const ALL_CONFIGS: InsuranceConfig[] = [
  // 생보 20
  samsung, ibk, kbLife, cardif, miraeasset, imLife, chubb, kyobo,
  shinhan, kdb, abl, dongyang, nonghyupLife, metlife, dbLife,
  hanaLife, heungkukLife, linaLife, fubon, hanwhaLife,
  // 손보 13
  hanaSonbo, kbSonbo, aig, lotte, heungkukFire, nonghyupSonbo,
  mgSonbo, dbSonbo, samsungFire, linaSonbo, hanwhaSonbo, meritz, hyundai,
];
