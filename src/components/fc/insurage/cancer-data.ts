/**
 * 10종 부위별 암 상세 데이터 (INDEX5용).
 * 발생률 출처: 국립암센터 2022 국가암등록통계.
 * 평균 치료비: HIRA 의료보장통계 + 학회 평균.
 */

import type { CancerDetail } from './CancerPage';

const COMMON_AMT_COVERAGE = [
  { matrix: '암::고액암진단비', name: '고액암진단비', recommend: 10000 },
  { matrix: '암::일반암진단비', name: '일반암진단비', recommend: 10000 },
];

export const CANCER_DETAILS: { riskKey: string; detail: CancerDetail }[] = [
  {
    riskKey: 'lung',
    detail: {
      key: 'lung', name: '폐암',
      description: '폐 조직에 발생하는 악성 종양으로, 한국 암 사망률 1위입니다.\n흡연이 가장 큰 위험인자이며 조기 발견이 어렵습니다.',
      incidence: '10만명당 약 60명',
      cost: '치료 평균 3,000~7,000만원',
      coverages: COMMON_AMT_COVERAGE,
      warningSigns: ['8주 이상 지속 기침', '혈담·객혈', '흉통·호흡곤란', '체중 감소·피로'],
      preventionTips: ['금연 (가장 중요)', '간접흡연 회피', '40세 이상 LDCT 검진', '미세먼지 회피'],
    },
  },
  {
    riskKey: 'liver',
    detail: {
      key: 'liver', name: '간암',
      description: '간세포암(HCC)이 80%를 차지합니다.\nB·C형 간염, 간경변, 알코올, 비만이 주요 위험인자입니다.',
      incidence: '10만명당 약 30명 (남성 더 높음)',
      cost: '치료 평균 4,000~8,000만원',
      coverages: COMMON_AMT_COVERAGE,
      warningSigns: ['우상복부 통증', '체중 감소', '복수 발생', '황달'],
      preventionTips: ['B형 간염 백신 접종', '음주 절제 (남 2잔/여 1잔 이내)', '40세 이상 6개월 1회 초음파+AFP', '간기능 정기 검사'],
    },
  },
  {
    riskKey: 'gallbladder',
    detail: {
      key: 'gallbladder', name: '담낭암',
      description: '담낭에 발생하는 악성 종양으로, 한국에서 발생률이 점차 증가하는 암입니다.\n비만·담석이 주요 위험인자입니다.',
      incidence: '10만명당 약 8명',
      cost: '치료 평균 3,000~5,000만원',
      coverages: COMMON_AMT_COVERAGE,
      warningSigns: ['우상복부 통증', '소화불량', '황달', '체중 감소'],
      preventionTips: ['체중 관리 (BMI 23 이하)', '담석 정기 모니터링', '저지방 식단', '간기능 검사'],
    },
  },
  {
    riskKey: 'pancreas',
    detail: {
      key: 'pancreas', name: '췌장암',
      description: '췌장에 발생하는 악성 종양으로, 5년 생존율이 매우 낮은 난치암입니다.\n흡연·당뇨·만성 췌장염·가족력이 위험인자입니다.',
      incidence: '10만명당 약 18명',
      cost: '치료 평균 5,000만원~1억원',
      coverages: [
        ...COMMON_AMT_COVERAGE,
        { matrix: '암::소액암진단비', name: '소액암진단비', recommend: 3000 },
      ],
      warningSigns: ['상복부 통증·등 통증', '체중 감소·식욕부진', '황달', '갑작스런 당뇨병 발병'],
      preventionTips: ['금연 (가장 중요)', '당뇨 적극 관리', '음주 절제', '40세 이상 가족력 시 EUS 검진'],
    },
  },
  {
    riskKey: 'prostate',
    detail: {
      key: 'prostate', name: '전립선암',
      description: '남성 전립선에 발생하는 암으로, 연령 증가와 함께 발병률이 높아집니다.\n조기 발견 시 5년 생존율이 매우 높습니다.',
      incidence: '10만명당 약 35명 (남성)',
      cost: '치료 평균 1,500~4,000만원',
      coverages: COMMON_AMT_COVERAGE,
      warningSigns: ['배뇨 곤란·잔뇨감', '혈뇨', '야간 빈뇨', '회음부·골반 통증'],
      preventionTips: ['50세 이상 PSA 검사', '저지방 식단', '토마토(라이코펜) 섭취', '정기 운동'],
    },
  },
  {
    riskKey: 'thyroid',
    detail: {
      key: 'thyroid', name: '갑상선암',
      description: '갑상선에 발생하는 암으로, 대부분 진행이 느리고 예후가 좋습니다.\n방사선 노출, 가족력이 위험인자입니다.',
      incidence: '10만명당 약 60명 (여성에 더 많음)',
      cost: '치료 평균 800~2,000만원',
      coverages: [
        { matrix: '암::소액암진단비', name: '소액암진단비', recommend: 3000 },
      ],
      warningSigns: ['목 앞쪽 혹·결절', '쉰 목소리·연하 곤란', '경부 림프절 비대', '갑상선 기능 변화'],
      preventionTips: ['목 부위 방사선 노출 회피', '요오드 균형 섭취', '갑상선 초음파 (가족력 시)', '정기 검진'],
    },
  },
  {
    riskKey: 'stomach',
    detail: {
      key: 'stomach', name: '위암',
      description: '위 점막에 발생하는 악성 종양으로, 한국인 발병률이 세계 최고 수준입니다.\nH.pylori 감염, 짠 음식, 흡연이 주요 위험인자입니다.',
      incidence: '10만명당 약 55명',
      cost: '치료 평균 2,000~5,000만원',
      coverages: COMMON_AMT_COVERAGE,
      warningSigns: ['지속적 소화불량', '명치 통증', '체중 감소·피로', '흑변·구토'],
      preventionTips: ['40세 이상 2년 1회 위내시경', 'H.pylori 검사·제균', '저염식', '금연'],
    },
  },
  {
    riskKey: 'kidney',
    detail: {
      key: 'kidney', name: '신장암',
      description: '신장 세포에 발생하는 악성 종양입니다.\n흡연·비만·고혈압·만성 신질환이 위험인자입니다.',
      incidence: '10만명당 약 12명',
      cost: '치료 평균 2,500~5,000만원',
      coverages: COMMON_AMT_COVERAGE,
      warningSigns: ['혈뇨', '옆구리 통증', '체중 감소', '발열·피로'],
      preventionTips: ['금연·체중 관리', '혈압 130/80 이하', '신기능 정기 검사', '충분한 수분 섭취'],
    },
  },
  {
    riskKey: 'colon',
    detail: {
      key: 'colon', name: '대장암',
      description: '대장에 발생하는 악성 종양으로, 한국 발병률이 빠르게 증가하는 암입니다.\n식이 습관·비만·가족력이 주요 위험인자입니다.',
      incidence: '10만명당 약 50명',
      cost: '치료 평균 2,500~6,000만원',
      coverages: COMMON_AMT_COVERAGE,
      warningSigns: ['배변 습관 변화', '혈변·점액변', '복통·복부 팽만', '체중 감소·피로'],
      preventionTips: ['50세 이상 5년 1회 대장내시경', '식이섬유 섭취', '붉은 고기·가공육 제한', '주 3회 운동'],
    },
  },
  {
    riskKey: 'bladder',
    detail: {
      key: 'bladder', name: '방광암',
      description: '방광 점막에 발생하는 악성 종양입니다.\n흡연이 가장 강한 위험인자이며 화학물질 노출도 위험합니다.',
      incidence: '10만명당 약 11명',
      cost: '치료 평균 2,000~4,000만원',
      coverages: COMMON_AMT_COVERAGE,
      warningSigns: ['무통성 혈뇨', '빈뇨·배뇨통', '잔뇨감', '하복부 통증'],
      preventionTips: ['금연 (가장 중요)', '충분한 수분 섭취', '화학물질 노출 회피', '정기 소변검사'],
    },
  },
];
