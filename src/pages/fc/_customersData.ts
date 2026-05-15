/* ── Customer 공유 타입 + mock 데이터 ──
 * PlannerCustomers (목록)과 PlannerCustomerDetail (상세) 페이지가 공유.
 * 백엔드 연동 시 mock 배열만 제거하고 API 결과로 교체. */

export interface Customer {
  id: number;
  status: 'active' | 'inactive';
  name: string;
  registeredAt: string;
  phone: string;
  address: string;
  dbType: string;
  manager: string;
  consultDate: string;
}

export type CustomerDetailTab = 'consult' | 'memo' | 'admin';

export interface MemoItem {
  id: string;
  text: string;
  date: string;
}

export const CUSTOMERS: Customer[] = [
  { id: 1, status: 'active', name: '윤지혜', registeredAt: '2025-12-01 11:43', phone: '010-6678-2608', address: '경기 의정부시 호암로 256 신일유토빌 113동 102호', dbType: '지문적성', manager: '양예지', consultDate: '2025-12-01 11:43' },
  { id: 2, status: 'active', name: '박준서', registeredAt: '2025-11-28 09:15', phone: '010-3421-8897', address: '서울 강남구 테헤란로 152 (역삼동)', dbType: '암보험', manager: '김민재', consultDate: '2025-11-30 14:00' },
  { id: 3, status: 'active', name: '이소연', registeredAt: '2025-11-25 16:32', phone: '010-9812-3305', address: '인천 남동구 구월동 1234 (구월아이파크)', dbType: '운전자보험', manager: '양예지', consultDate: '2025-11-27 10:30' },
  { id: 4, status: 'active', name: '최도현', registeredAt: '2025-11-20 13:22', phone: '010-5523-7741', address: '부산 해운대구 센텀중앙로 55 (우동)', dbType: '종신보험', manager: '이지훈', consultDate: '2025-11-22 15:00' },
  { id: 5, status: 'active', name: '한수진', registeredAt: '2025-11-18 11:05', phone: '010-2234-6690', address: '대전 유성구 대학로 99 (궁동)', dbType: '지문적성', manager: '김민재', consultDate: '2025-11-20 09:00' },
];
