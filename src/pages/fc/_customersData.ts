/* 고객관리 화면 공유 타입.
 * 실데이터(목록·상세·접촉이력)는 백엔드 API(plannerApi.customer.*) + types/planner.ts 사용.
 * 이 파일에는 UI 상태용 타입만 남김. */

export type CustomerDetailTab = 'consult' | 'memo' | 'admin';
