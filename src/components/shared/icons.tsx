/**
 * 공용 아이콘 컴포넌트.
 *
 * - Lucide(https://lucide.dev) 스타일의 inline SVG.
 * - `currentColor`를 stroke로 사용해서 부모의 `color` 속성을 그대로 따른다.
 * - 새 아이콘이 필요하면 이 파일에 추가하고 export 한다.
 */

interface IconProps {
  size?: number;
}

export function SearchIcon({ size = 14 }: IconProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
    >
      <circle cx="11" cy="11" r="8" />
      <path d="m21 21-4.3-4.3" />
    </svg>
  );
}
