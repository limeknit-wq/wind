import type { NoticeTemplate, NoticeTemplateType } from '../../../../types/notice';

/**
 * 통지 템플릿 10종 기본 정의.
 *
 * - 서버(noticeApi.getTemplates)에서 내려온 값이 우선이며, 비어있을 때 이 기본값으로 폴백한다.
 * - 본문 치환 토큰: {수신인} {발신인} {청구금액} {기한}
 */

/** 셀렉트/필터용 옵션 */
export const TEMPLATE_TYPE_OPTIONS: { label: string; value: NoticeTemplateType }[] = [
  { label: '환수금', value: 'clawback' },
  { label: '정착지원금', value: 'settlement' },
  { label: '대여금', value: 'loan' },
  { label: '물품반환', value: 'goodsReturn' },
  { label: '보증보험', value: 'guarantee' },
  { label: '고객정보', value: 'customerInfo' },
  { label: '해촉', value: 'termination' },
  { label: '미수금', value: 'receivable' },
  { label: '계약자료', value: 'contractDoc' },
  { label: '전산ID', value: 'systemId' },
];

export function templateTypeLabel(type: NoticeTemplateType | string | undefined): string {
  return TEMPLATE_TYPE_OPTIONS.find((o) => o.value === type)?.label || String(type ?? '');
}

const GREETING = '귀하의 무궁한 발전과 건승을 기원합니다.';

/** 금전 청구형 마무리 (지급명령·소송·강제집행 예고) */
const CLOSING_CLAIM = [
  '본 통지는 위 채권의 이행을 최고(催告)하기 위한 것이며, 귀하께서 상기 기한 내에 성실히 이행하여 주실 것을 정중히 요청합니다.',
  '만약 위 기한까지 이행되지 아니할 경우, 부득이 지급명령 신청 또는 민사소송 제기와 함께 귀하의 급여·예금·부동산 등 재산에 대한 가압류 및 강제집행 등 관련 법령에 따른 일체의 법적 절차를 진행할 수 있으며, 이에 따른 소송비용 및 지연손해금 일체는 귀하가 부담하게 됨을 알려드립니다.',
  '아울러 본 건이 원만히 해결되기를 바라며, 이의가 있거나 협의를 원하시는 경우 본 통지 수령일로부터 7일 이내에 아래 발신인에게 회신하여 주시기 바랍니다.',
];

/** 의무 이행·고지형 마무리 (민·형사 책임 고지) */
const CLOSING_NOTICE = [
  '본 통지는 위 사항을 명확히 고지하기 위한 것이며, 귀하께서 상기 기한 내에 성실히 이행·협조하여 주실 것을 요청합니다.',
  '정당한 사유 없이 이를 이행하지 아니하거나 회사의 정당한 권리 및 고객의 권익을 침해하는 행위를 하실 경우, 관련 법령 및 계약에 따라 민·형사상의 책임을 물을 수 있음을 알려드립니다.',
  '본 통지에 이의가 있으신 경우, 수령일로부터 7일 이내에 아래 발신인에게 서면으로 회신하여 주시기 바랍니다.',
];

/** 두문 인사 + 번호 본문(사실관계→청구취지→근거→마무리) + 발신인 으로 본문을 조립 */
function buildBody(factClauses: string[], closing: string[]): string {
  const clauses = [GREETING, ...factClauses, ...closing];
  const numbered = clauses.map((c, i) => `${i + 1}. ${c}`).join('\n\n');
  return `수신인 {수신인} 귀하\n\n${numbered}\n\n발신인 : {발신인}`;
}

const BODIES: Record<NoticeTemplateType, { name: string; title: string; body: string; attachmentFormName: string }> = {
  clawback: {
    name: '환수금 반환 청구 내용증명',
    title: '환수금 반환 청구 통지서',
    body: buildBody([
      '귀하는 회사(이하 "회사"라 합니다)와 보험모집 위촉계약을 체결하고 모집업무를 수행하면서, 회사로부터 모집수수료 및 각종 지원금을 지급받은 사실이 있습니다.',
      '그러나 귀하가 모집한 계약 중 일부가 청약철회·조기 해지 또는 실효되는 등 환수 사유가 발생하여, 위촉계약서 및 수수료 지급규정에 따라 기지급된 금원 중 별첨 산출내역과 같이 환수 대상 금액 {청구금액}이 확정되었습니다.',
      '이에 회사는 귀하에게 위 환수금 {청구금액}을 {기한}까지 회사가 지정하는 아래 계좌로 반환하여 주실 것을 청구합니다. (입금계좌 : ____은행 ___-______-____, 예금주 ____)',
      '위 금원은 위촉계약 및 수수료 지급규정에 근거한 것으로, 기한이 경과할 경우 민법 제387조에 따른 이행지체의 책임이 발생하며 미납액에 대하여 약정 지연손해금이 가산됩니다.',
    ], CLOSING_CLAIM),
    attachmentFormName: '환수금_산출내역서.xlsx',
  },
  settlement: {
    name: '정착지원금 반환 청구 내용증명',
    title: '정착지원금 반환 청구 통지서',
    body: buildBody([
      '귀하는 회사와 위촉계약을 체결하면서, 일정 기간의 근속 및 활동을 조건으로 정착지원금을 선(先)지급받았습니다.',
      '그러나 귀하가 약정한 의무근속기간을 충족하지 못하고 중도에 활동을 중단·해촉됨에 따라, 약정에 의하여 미경과 기간에 비례한 정착지원금의 반환사유가 발생하였고, 그 반환금액은 별첨 정산내역과 같이 {청구금액}으로 확정되었습니다.',
      '이에 회사는 위 반환금 {청구금액}을 {기한}까지 회사가 지정하는 아래 계좌로 반환하여 주실 것을 청구합니다.',
      '위 반환금은 정착지원금 약정서 해당 조항에 근거한 것으로, 기한이 경과할 경우 약정 지연손해금이 가산됩니다.',
    ], CLOSING_CLAIM),
    attachmentFormName: '정착지원금_정산내역서.xlsx',
  },
  loan: {
    name: '대여금 반환 청구 내용증명',
    title: '대여금 반환 청구 통지서',
    body: buildBody([
      '귀하는 회사로부터 금전을 대여받으면서 그 변제기 및 상환방법을 약정한 사실이 있습니다.',
      '그러나 약정한 변제기가 도래하였음에도 원금 및 약정이자의 일부가 변제되지 아니하여, 현재 미상환 잔액이 별첨 잔액확인내역과 같이 {청구금액}에 이르고 있습니다.',
      '이에 회사는 위 대여금 잔액 {청구금액}을 {기한}까지 회사가 지정하는 아래 계좌로 변제하여 주실 것을 청구합니다.',
      '위 채권은 금전소비대차계약 및 민법 제598조에 근거한 것으로, 기한이 경과할 경우 약정 지연이자가 가산됩니다.',
    ], CLOSING_CLAIM),
    attachmentFormName: '대여금_잔액확인서.xlsx',
  },
  goodsReturn: {
    name: '회사 물품 반환 청구 내용증명',
    title: '회사 물품 반환 청구 통지서',
    body: buildBody([
      '회사는 귀하의 업무수행을 위하여 노트북·태블릿·사원증·영업용 기자재 및 홍보물 등 회사 소유의 물품을 대여 또는 지급한 사실이 있습니다.',
      '위촉계약이 종료되었음에도 귀하는 별첨 물품목록에 기재된 물품을 반환하지 아니하고 있는바, 이에 대한 반환의무가 발생하였습니다.',
      '이에 회사는 별첨 목록의 물품 일체를 {기한}까지 회사로 반환(원상회복)하여 주실 것을 요청하며, 분실·훼손 등으로 반환이 불가능한 경우에는 동종의 신품 또는 그 시가 상당액 {청구금액}을 변상하여 주실 것을 청구합니다.',
    ], CLOSING_CLAIM),
    attachmentFormName: '반환대상_물품목록.xlsx',
  },
  guarantee: {
    name: '보증보험 구상금 청구 내용증명',
    title: '보증보험 구상금 청구 통지서',
    body: buildBody([
      '귀하는 위촉계약 체결 시 신원보증을 위하여 보증보험에 가입하였거나, 회사가 귀하의 채무에 관하여 보증보험 등을 통해 대위변제할 수 있는 지위에 있습니다.',
      '귀하의 채무불이행으로 인하여 회사(또는 보험자)가 보험금을 지급·대위변제함에 따라, 귀하에 대한 구상금 채권 {청구금액}이 발생하였습니다.',
      '이에 회사는 위 구상금 {청구금액}을 {기한}까지 회사가 지정하는 아래 계좌로 지급하여 주실 것을 청구합니다.',
      '위 구상권은 보증보험 약관 및 상법 제682조(보험자대위) 등에 근거한 것으로, 기한이 경과할 경우 약정 지연손해금이 가산됩니다.',
    ], CLOSING_CLAIM),
    attachmentFormName: '보증보험_청구내역서.xlsx',
  },
  customerInfo: {
    name: '고객정보 반환·파기 요청 내용증명',
    title: '고객정보 반환 및 파기 요청 통지서',
    body: buildBody([
      '귀하는 회사와의 위촉계약을 수행하는 과정에서 회사가 제공하였거나 보험모집 과정에서 취득한 고객의 개인정보를 보유하고 있습니다.',
      '위촉계약의 종료로 위 개인정보를 보유·이용할 법적 근거가 소멸하였는바, 「개인정보 보호법」 제21조에 따라 이를 지체 없이 반환 또는 파기할 의무가 있습니다.',
      '이에 회사는 귀하가 보유한 회사 제공·취득 고객정보 일체(전자파일 및 출력물, 사본을 포함합니다)를 {기한}까지 회사에 반환하고 보유 중인 사본을 모두 파기한 후, 별첨 양식에 의한 파기확인서를 제출하여 주실 것을 요청합니다.',
      '위 정보를 무단으로 이용하거나 제3자에게 제공·유출할 경우, 「개인정보 보호법」 등 관련 법령에 따라 형사처벌 및 민사상 손해배상 책임을 부담하게 됨을 엄중히 고지합니다.',
    ], CLOSING_NOTICE),
    attachmentFormName: '고객정보_반환확인서.xlsx',
  },
  termination: {
    name: '위촉계약 해촉 통지',
    title: '위촉계약 해촉 통지서',
    body: buildBody([
      '귀하는 회사와 보험모집 위촉계약을 체결하고 모집업무를 수행하여 온 자입니다.',
      '그러나 별첨 사유서에 기재된 바와 같이 위촉계약 및 모집질서에 관한 사항을 위반(또는 장기 무실적·관계법령 위반 등)한 사실이 확인되어, 회사는 위촉계약 해당 조항에 따라 귀하와의 위촉계약을 해촉하기로 결정하였습니다.',
      '이에 회사는 귀하에 대한 위촉계약이 {기한}자로 해촉되어 그 효력이 종료됨을 통지합니다.',
      '해촉의 효력 발생과 동시에 귀하의 보험회사 사용인코드는 말소되며, 미정산 수수료 및 환수금의 정산과 회사 지급 물품·계약자료·고객정보·전산 접근권한(ID)의 반납·회수 절차가 진행됨을 알려드립니다.',
    ], CLOSING_NOTICE),
    attachmentFormName: '해촉_사유서.xlsx',
  },
  receivable: {
    name: '미수금 청구 내용증명',
    title: '미수금 청구 통지서',
    body: buildBody([
      '귀하는 회사와의 거래 및 수수료 정산 과정에서 회사에 지급하여야 할 미수금이 발생한 사실이 있습니다.',
      '회사는 수회에 걸쳐 위 미수금의 납부를 요청하였으나, 현재까지 별첨 명세와 같이 {청구금액}이 미납 상태로 남아 있습니다.',
      '이에 회사는 위 미수금 {청구금액}을 {기한}까지 회사가 지정하는 아래 계좌로 납부하여 주실 것을 청구합니다.',
      '기한이 경과할 경우 민법 제387조에 따른 이행지체의 책임이 발생하며, 미납액에 대하여 약정 지연손해금이 가산됩니다.',
    ], CLOSING_CLAIM),
    attachmentFormName: '미수금_명세서.xlsx',
  },
  contractDoc: {
    name: '계약 관련 자료 반환 요청 내용증명',
    title: '계약 관련 자료 반환 요청 통지서',
    body: buildBody([
      '귀하는 보험모집 업무를 수행하는 과정에서 보험계약 청약서·상품설명서·고객 제출서류 등 계약 관련 자료를 보유하고 있습니다.',
      '위촉계약의 종료로 위 자료를 보유할 근거가 소멸하였으므로, 귀하는 이를 회사에 반환할 의무가 있습니다.',
      '이에 회사는 귀하가 보유한 계약서 및 그 부속서류 일체(사본을 포함합니다)를 {기한}까지 회사에 반환하고 보유 중인 사본을 파기하여 주실 것을 요청합니다.',
      '위 자료를 임의로 보관·이용하거나 외부에 유출할 경우, 관련 법령 및 계약에 따른 책임을 부담하게 됨을 알려드립니다.',
    ], CLOSING_NOTICE),
    attachmentFormName: '계약자료_목록.xlsx',
  },
  systemId: {
    name: '전산 접근권한(ID) 회수 통지',
    title: '전산 접근권한(ID) 회수 통지서',
    body: buildBody([
      '회사는 귀하의 업무수행을 위하여 회사 정보시스템에 대한 접근권한(ID)을 부여한 사실이 있습니다.',
      '위촉계약의 종료로 위 접근권한을 유지할 근거가 소멸함에 따라, 회사는 귀하에게 부여된 정보시스템 계정 일체를 {기한}자로 회수·비활성화할 예정임을 통지합니다.',
      '회수 예정일 이후 회사 정보시스템에 무단으로 접속하거나 자료를 반출·삭제하려 시도할 경우, 「정보통신망 이용촉진 및 정보보호 등에 관한 법률」 등 관련 법령에 따라 민·형사상 책임을 부담하게 됨을 고지합니다.',
      '계정 회수와 관련하여 보관 중인 자료의 인수인계가 필요한 경우, 회수 예정일 전까지 아래 발신인에게 연락하여 주시기 바랍니다.',
    ], CLOSING_NOTICE),
    attachmentFormName: '전산ID_회수확인서.xlsx',
  },
};

/** 종류별 기본 템플릿 1건 생성 */
export function defaultTemplate(type: NoticeTemplateType): NoticeTemplate {
  const b = BODIES[type];
  return {
    id: `default-${type}`,
    type,
    name: b.name,
    title: b.title,
    body: b.body,
    attachmentFormName: b.attachmentFormName,
    useYn: 'Y',
  };
}

/** 10종 기본 템플릿 전체 */
export function defaultTemplates(): NoticeTemplate[] {
  return TEMPLATE_TYPE_OPTIONS.map((o) => defaultTemplate(o.value));
}

/** 본문 치환 토큰을 실제 값으로 채운다. */
export function fillTemplate(
  body: string,
  vars: { receiver?: string; sender?: string; claimAmount?: string; dueDate?: string },
): string {
  return body
    .replace(/\{수신인\}/g, vars.receiver || '________')
    .replace(/\{발신인\}/g, vars.sender || '________')
    .replace(/\{청구금액\}/g, vars.claimAmount || '________')
    .replace(/\{기한\}/g, vars.dueDate || '________');
}
