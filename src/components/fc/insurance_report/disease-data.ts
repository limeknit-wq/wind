/**
 * 9종 질병 상세 데이터 (INDEX4용).
 * 텍스트 콘텐츠 + 관련 보장 담보 매핑.
 * 출처: 메디에이지 인슈에이지 본문 + 임상 가이드 요약.
 */

import type { DiseaseDetail } from './DiseasePage';

export const DISEASE_DETAILS: { riskKey: string; detail: DiseaseDetail }[] = [
  {
    riskKey: 'obesity',
    detail: {
      key: 'obesity', name: '비만',
      description: '비만은 체내에 지방이 과도하게 축적된 상태로, 다양한 만성질환의 원인이 됩니다.\n특히 복부비만은 대사증후군·심혈관질환·당뇨병의 강력한 위험인자입니다.',
      cost: '연 평균 350만원',
      coverages: [
        { matrix: '주택/생활::치매진단', name: '비만수술비', recommend: 500 },
      ],
      warningSigns: [
        'BMI 25 이상 (한국 기준 비만)',
        '허리둘레 남 90cm / 여 85cm 이상',
        '체중 증가가 빠른 경우',
        '코골이·수면무호흡 동반',
      ],
      preventionTips: [
        '주 3회 이상 30분 유산소 운동',
        '저열량 식단 유지 (1,500~1,800kcal)',
        '단순당·트랜스지방 제한',
        '정기적 체중 모니터링',
      ],
    },
  },
  {
    riskKey: 'hyperlipidemia',
    detail: {
      key: 'hyperlipidemia', name: '고지혈증',
      description: '고지혈증은 혈중 콜레스테롤·중성지방이 비정상적으로 높은 상태로,\n동맥경화의 주된 원인이 되어 심뇌혈관질환의 위험을 높입니다.',
      cost: '연 평균 80만원 (약물치료 기준)',
      coverages: [],
      warningSigns: [
        '총콜레스테롤 240 mg/dL 이상',
        'LDL 콜레스테롤 160 mg/dL 이상',
        '중성지방 200 mg/dL 이상',
        'HDL 콜레스테롤 40 mg/dL 미만',
      ],
      preventionTips: [
        '포화지방·트랜스지방 섭취 제한',
        '식이섬유·오메가3 섭취 증가',
        '주 150분 이상 중강도 유산소 운동',
        '금연·절주 실천',
      ],
    },
  },
  {
    riskKey: 'hypertension',
    detail: {
      key: 'hypertension', name: '고혈압',
      description: '고혈압은 수축기 140 또는 이완기 90 mmHg 이상이 지속되는 상태입니다.\n뇌졸중·심근경색·신장질환 등 합병증의 직접적 원인이 됩니다.',
      cost: '연 평균 60만원 (지속 약물치료 기준)',
      coverages: [],
      warningSigns: [
        '두통, 어지러움이 자주 있음',
        '코피가 자주 남',
        '안구·시야 변화',
        '가족력 (부모 고혈압)',
      ],
      preventionTips: [
        '저염식 (소금 5g/일 이하)',
        '체중 관리 (BMI 23 이하)',
        '주 3회 이상 유산소 운동',
        '정기 혈압 측정 (월 1회)',
      ],
    },
  },
  {
    riskKey: 'diabetes',
    detail: {
      key: 'diabetes', name: '당뇨병',
      description: '당뇨병은 인슐린 분비 또는 작용 결함으로 혈당이 만성적으로 높아지는 질환입니다.\n망막·신장·신경 합병증과 심혈관질환 위험을 크게 증가시킵니다.',
      cost: '연 평균 200만원 (합병증 시 1,000만원 이상)',
      coverages: [],
      warningSigns: [
        '공복혈당 126 mg/dL 이상',
        '체중 감소·다음·다뇨',
        '시야 흐림·피로감',
        '상처 회복이 늦음',
      ],
      preventionTips: [
        '단순당·정제탄수화물 제한',
        '체중 5% 이상 감량 (과체중 시)',
        '주 3회 이상 유산소+근력 운동',
        '연 1회 공복혈당·HbA1c 검사',
      ],
    },
  },
  {
    riskKey: 'ischemicHeart',
    detail: {
      key: 'ischemicHeart', name: '허혈성 심장질환',
      description: '관상동맥이 좁아지거나 막혀 심근에 혈액이 충분히 공급되지 않는 상태입니다.\n협심증·심근경색의 주요 원인입니다.',
      cost: '치료 평균 1,500~3,000만원 (시술·수술 포함)',
      coverages: [
        { matrix: '심장::허혈성심장질환진단비', name: '허혈성심장질환진단비', recommend: 10000 },
      ],
      warningSigns: [
        '운동 시 가슴 압박감',
        '호흡곤란·식은땀',
        '왼쪽 팔·턱 방사통',
        '피로감 동반',
      ],
      preventionTips: [
        '금연 (가장 중요)',
        '혈압·콜레스테롤·혈당 관리',
        '주 150분 중강도 유산소 운동',
        '지중해식 식단 (생선·견과류·채소)',
      ],
    },
  },
  {
    riskKey: 'acuteMI',
    detail: {
      key: 'acuteMI', name: '급성 심근경색',
      description: '관상동맥이 갑자기 막혀 심근이 괴사하는 응급 상황입니다.\n발병 후 1시간 이내 치료가 생존율을 결정합니다.',
      cost: '치료 평균 2,000~5,000만원 + 장기 재활',
      coverages: [
        { matrix: '심장::급성심근경색증진단비', name: '급성심근경색증진단비', recommend: 10000 },
      ],
      warningSigns: [
        '30분 이상 지속되는 가슴 통증',
        '식은땀·구토 동반',
        '안색 창백·실신',
        '말투·동작 둔화',
      ],
      preventionTips: [
        '혈관 위험인자 적극 관리',
        '아스피린·스타틴 (의사 처방 시)',
        '응급 증상 시 119 즉시 신고',
        '정기 심전도·관상동맥 CT',
      ],
    },
  },
  {
    riskKey: 'cerebrovascular',
    detail: {
      key: 'cerebrovascular', name: '뇌혈관질환',
      description: '뇌의 혈관이 막히거나 터져 발생하는 질환을 통칭합니다.\n뇌졸중·뇌출혈·일과성 허혈 발작 등이 포함됩니다.',
      cost: '치료 평균 3,000만원 + 후유증 관리비',
      coverages: [
        { matrix: '뇌::뇌혈관질환진단비', name: '뇌혈관질환진단비', recommend: 5000 },
      ],
      warningSigns: [
        '갑작스런 한쪽 마비',
        '말이 어눌해짐',
        '시야 흐림·복시',
        '심한 두통·어지러움',
      ],
      preventionTips: [
        '혈압 130/80 이하 유지',
        '심방세동 검진 (60세 이상)',
        '저염식·지중해식 식단',
        '금연·절주 실천',
      ],
    },
  },
  {
    riskKey: 'stroke',
    detail: {
      key: 'stroke', name: '뇌졸중',
      description: '뇌혈관이 막히거나(뇌경색) 터져서(뇌출혈) 발생하는 응급 상황입니다.\n사망·중증 후유장해의 주요 원인입니다.',
      cost: '치료 + 재활 평균 5,000만원~1억원',
      coverages: [
        { matrix: '뇌::뇌졸중진단비', name: '뇌졸중진단비', recommend: 7000 },
      ],
      warningSigns: [
        'FAST 신호 (얼굴 비대칭/팔 마비/말 어눌함/시간)',
        '갑작스런 균형감각 상실',
        '한쪽 시야 결손',
        '심한 어지러움·구토',
      ],
      preventionTips: [
        '고혈압·당뇨 적극 관리',
        '심방세동 발견 시 항응고제',
        '금연 (위험 50% 감소)',
        '주 3회 유산소 운동',
      ],
    },
  },
  {
    riskKey: 'dementia',
    detail: {
      key: 'dementia', name: '치매',
      description: '인지 기능이 점진적으로 저하되어 일상생활에 지장을 주는 질환입니다.\n알츠하이머병·혈관성 치매가 주요 유형입니다.',
      cost: '연 평균 1,500~2,500만원 (간병비 포함)',
      coverages: [
        { matrix: '주택/생활::치매진단', name: '치매진단비', recommend: 5000 },
      ],
      warningSigns: [
        '최근 일을 자주 잊음',
        '익숙한 장소에서 길을 잃음',
        '단어가 잘 떠오르지 않음',
        '감정 기복·우울증 동반',
      ],
      preventionTips: [
        '지중해식 식단 (오메가3·항산화)',
        '주 3회 이상 유산소 운동',
        '독서·퍼즐 등 인지 활동',
        '사회적 교류 유지',
      ],
    },
  },
];
