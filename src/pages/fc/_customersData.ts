/* ── Customer 공유 타입 + mock 데이터 ──
 * PlannerCustomers (목록)과 PlannerCustomerDetail (상세) 페이지가 공유.
 * 백엔드 연동 시 mock 배열만 제거하고 API 결과로 교체. */

export interface Customer {
  id: number;
  status: '대기' | '진행' | '계약' | '취소';
  name: string;
  age: number;
  gender: '남성' | '여성';
  tags: string[];
  todayContact: '전화' | '문자' | '방문' | '일정' | '-';
  occupation: string;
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
  { id: 1, status: '진행', name: '윤지혜', age: 52, gender: '여성', tags: ['가망', '재방문'], todayContact: '전화', occupation: '주부', registeredAt: '2025-12-01 11:43', phone: '010-6678-2608', address: '경기 의정부시 호암로 256 신일유토빌 113동 102호', dbType: '지문적성', manager: '양예지', consultDate: '2025-12-01 11:43' },
  { id: 2, status: '계약', name: '박준서', age: 41, gender: '남성', tags: ['VIP', '장기', '소개'], todayContact: '문자', occupation: '회사원', registeredAt: '2025-11-28 09:15', phone: '010-3421-8897', address: '서울 강남구 테헤란로 152 (역삼동)', dbType: '암보험', manager: '김민재', consultDate: '2025-11-30 14:00' },
  { id: 3, status: '대기', name: '이소연', age: 35, gender: '여성', tags: ['신규'], todayContact: '방문', occupation: '교사', registeredAt: '2025-11-25 16:32', phone: '010-9812-3305', address: '인천 남동구 구월동 1234 (구월아이파크)', dbType: '운전자보험', manager: '양예지', consultDate: '2025-11-27 10:30' },
  { id: 4, status: '취소', name: '최도현', age: 47, gender: '남성', tags: ['장기', '가족계약'], todayContact: '-', occupation: '자영업', registeredAt: '2025-11-20 13:22', phone: '010-5523-7741', address: '부산 해운대구 센텀중앙로 55 (우동)', dbType: '종신보험', manager: '이지훈', consultDate: '2025-11-22 15:00' },
  { id: 5, status: '진행', name: '한수진', age: 29, gender: '여성', tags: ['가망'], todayContact: '일정', occupation: '디자이너', registeredAt: '2025-11-18 11:05', phone: '010-2234-6690', address: '대전 유성구 대학로 99 (궁동)', dbType: '지문적성', manager: '김민재', consultDate: '2025-11-20 09:00' },
  { id: 6, status: '계약', name: '정유나', age: 38, gender: '여성', tags: ['VIP', '재계약'], todayContact: '문자', occupation: '의사', registeredAt: '2025-11-15 14:08', phone: '010-7741-2298', address: '광주 서구 상무대로 312 (치평동)', dbType: '암보험', manager: '이지훈', consultDate: '2025-11-17 16:00' },
  { id: 7, status: '대기', name: '강민호', age: 55, gender: '남성', tags: ['장기', '소개', '가족계약'], todayContact: '방문', occupation: '공무원', registeredAt: '2025-11-12 10:42', phone: '010-1129-8854', address: '울산 남구 삼산로 217 (삼산동)', dbType: '종신보험', manager: '양예지', consultDate: '2025-11-14 11:30' },
  { id: 8, status: '진행', name: '문서영', age: 33, gender: '여성', tags: ['신규'], todayContact: '전화', occupation: '간호사', registeredAt: '2025-11-08 17:21', phone: '010-5566-3321', address: '경기 성남시 분당구 판교로 256 (백현동)', dbType: '운전자보험', manager: '김민재', consultDate: '2025-11-10 13:00' },
  { id: 9, status: '취소', name: '오상현', age: 49, gender: '남성', tags: ['가망', '재방문'], todayContact: '-', occupation: '엔지니어', registeredAt: '2025-11-05 09:56', phone: '010-8823-4477', address: '대구 수성구 동대구로 123 (범어동)', dbType: '암보험', manager: '이지훈', consultDate: '2025-11-07 10:00' },
  { id: 10, status: '진행', name: '서지원', age: 27, gender: '여성', tags: ['신규', '온라인'], todayContact: '문자', occupation: '프리랜서', registeredAt: '2025-11-01 13:14', phone: '010-9988-1122', address: '서울 마포구 양화로 188 (서교동)', dbType: '지문적성', manager: '양예지', consultDate: '2025-11-03 14:30' },
];
