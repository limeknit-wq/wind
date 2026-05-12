export * from './ui';
export * from './common';
export * from './hr';
export * from './contract';
export * from './commission';
export * from './compliance';
export * from './auto';
export * from './accounting';
export * from './board';
export * from './system';
export * from './mypage';
export * from './stats';
export * from './admin';
export * from './planner';

/** 페이지네이션 응답 래퍼 */
export interface PageResponse<T> {
  content: T[];
  totalElements: number;
  totalPages: number;
  currentPage: number;
}
