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

interface IconPropsWithClass extends IconProps {
  className?: string;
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

export function XIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M18 6 6 18" />
      <path d="M6 6l12 12" />
    </svg>
  );
}

export function ChevronDownIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="m6 9 6 6 6-6" />
    </svg>
  );
}

export function ExternalLinkIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M15 3h6v6" />
      <path d="M10 14 21 3" />
      <path d="M21 14v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h6" />
    </svg>
  );
}

export function CalendarIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M8 2v4" />
      <path d="M16 2v4" />
      <path d="M3 10h18" />
      <rect x="3" y="4" width="18" height="18" rx="2" ry="2" />
    </svg>
  );
}

export function CopyIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <rect x="9" y="9" width="13" height="13" rx="2" ry="2" />
      <path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1" />
    </svg>
  );
}

export function TrashIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M3 6h18" />
      <path d="M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2" />
      <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6" />
      <path d="M10 11v6" />
      <path d="M14 11v6" />
    </svg>
  );
}

export function SparklesIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M12 2l1.2 4.6L18 8l-4.8 1.4L12 14l-1.2-4.6L6 8l4.8-1.4L12 2Z" />
      <path d="M19 13l.7 2.7L22 16l-2.3.3L19 19l-.7-2.7L16 16l2.3-.3L19 13Z" />
      <path d="M4.5 13l.7 2.7L7.5 16l-2.3.3L4.5 19l-.7-2.7L1.5 16l2.3-.3.7-2.7Z" />
    </svg>
  );
}

export function UsersIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M16 11a4 4 0 1 0-8 0" />
      <path d="M12 11a4 4 0 0 0-4 4v1" />
      <path d="M16 16v-1a4 4 0 0 0-4-4" />
      <path d="M20 16v-1a4 4 0 0 0-3-3.9" />
      <path d="M4 16v-1a4 4 0 0 1 3-3.9" />
    </svg>
  );
}

export function LightbulbIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M9 18h6" />
      <path d="M10 22h4" />
      <path d="M8 14a6 6 0 1 1 8 0c-1.2 1-2 2.3-2 4H10c0-1.7-.8-3-2-4Z" />
    </svg>
  );
}

export function BrainIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M8 4a3 3 0 0 1 3-3c1.1 0 2 .6 2.5 1.4A3 3 0 0 1 16 4a3 3 0 0 1 3 3c0 .6-.2 1.1-.4 1.6A3 3 0 0 1 20 11a3 3 0 0 1-2 2.8V16a3 3 0 0 1-3 3h-1" />
      <path d="M16 19H9a3 3 0 0 1-3-3v-2.2A3 3 0 0 1 4 11a3 3 0 0 1 1.4-2.4A3 3 0 0 1 5 7a3 3 0 0 1 3-3" />
      <path d="M12 6v12" />
    </svg>
  );
}

// Figma-derived filled icons (use currentColor fill).
export function RecommendScriptIcon({ size = 18, className }: IconPropsWithClass) {
  // Person + broadcast waves icon
  return (
    <svg width={size} height={size} viewBox="0 0 64 48" fill="none" className={className} aria-hidden="true">
      <circle cx="18" cy="16" r="9" fill="currentColor" />
      <path
        d="M6 44c0-10.5 8.5-19 19-19s19 8.5 19 19"
        fill="none"
        stroke="currentColor"
        strokeWidth="10"
        strokeLinecap="round"
      />
      <path
        d="M44 10c8 4.5 12 12.2 12 21"
        fill="none"
        stroke="currentColor"
        strokeWidth="10"
        strokeLinecap="round"
      />
      <path
        d="M44 26c4.6 2.6 7 6.9 7 12"
        fill="none"
        stroke="currentColor"
        strokeWidth="10"
        strokeLinecap="round"
      />
    </svg>
  );
}

export function AutoScheduleIcon({ size = 18, className }: IconPropsWithClass) {
  // Filled calendar icon
  return (
    <svg width={size} height={size} viewBox="0 0 48 48" fill="none" className={className} aria-hidden="true">
      <path
        d="M12 6a4 4 0 0 1 4-4h16a4 4 0 0 1 4 4v6H12V6Z"
        fill="currentColor"
        opacity="0.55"
      />
      <path
        d="M10 10h28a6 6 0 0 1 6 6v20a8 8 0 0 1-8 8H12a8 8 0 0 1-8-8V16a6 6 0 0 1 6-6Z"
        fill="currentColor"
      />
      <circle cx="16" cy="26" r="2.4" fill="#0f0f19" opacity="0.9" />
      <circle cx="24" cy="26" r="2.4" fill="#0f0f19" opacity="0.9" />
      <circle cx="32" cy="26" r="2.4" fill="#0f0f19" opacity="0.9" />
      <circle cx="16" cy="34" r="2.4" fill="#0f0f19" opacity="0.9" />
      <circle cx="24" cy="34" r="2.4" fill="#0f0f19" opacity="0.9" />
      <circle cx="32" cy="34" r="2.4" fill="#0f0f19" opacity="0.9" />
    </svg>
  );
}

export function PhoneCallIcon({ size = 18 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z" />
    </svg>
  );
}

export function ChatBubbleIcon({ size = 18 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z" />
    </svg>
  );
}

export function HistoryIcon({ size = 18 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M3 3v5h5" />
      <path d="M3.05 13A9 9 0 1 0 6 5.3L3 8" />
      <path d="M12 7v5l4 2" />
    </svg>
  );
}

export function PersonIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2" />
      <circle cx="12" cy="7" r="4" />
    </svg>
  );
}

export function MapPinIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z" />
      <circle cx="12" cy="10" r="3" />
    </svg>
  );
}

export function TagIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M12 2H2v10l9.29 9.29c.94.94 2.48.94 3.42 0l6.58-6.58c.94-.94.94-2.48 0-3.42L12 2Z" />
      <path d="M7 7h.01" />
    </svg>
  );
}

export function LinkIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71" />
      <path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71" />
    </svg>
  );
}

export function CartIcon({ size = 18 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z" />
      <path d="M3 6h18" />
      <path d="M16 10a4 4 0 0 1-8 0" />
    </svg>
  );
}

export function BellIcon({ size = 18 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9" />
      <path d="M10.3 21a1.94 1.94 0 0 0 3.4 0" />
    </svg>
  );
}

export function ChevronLeftIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="m15 18-6-6 6-6" />
    </svg>
  );
}

export function ChevronRightIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="m9 18 6-6-6-6" />
    </svg>
  );
}

// Planner Dashboard – DB Store item icons (Fluent UI System Icons derived)
export function ShieldCrossIcon({ size = 20 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
      <path fillRule="evenodd" clipRule="evenodd" d="M10.277 2.084a.5.5 0 0 0-.554 0a15.05 15.05 0 0 1-6.294 2.421A.5.5 0 0 0 3 5v4.5c0 3.891 2.307 6.73 6.82 8.467a.5.5 0 0 0 .36 0C14.693 16.23 17 13.39 17 9.5V5a.5.5 0 0 0-.43-.495a15.05 15.05 0 0 1-6.293-2.421M8.75 5.5h2.5v2.25H13.5v2.5h-2.25V12.5h-2.5v-2.25H6.5v-2.5h2.25z" />
    </svg>
  );
}

export function VehicleCarIcon({ size = 20 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
      <path d="M6 16v1a1 1 0 1 1-2 0v-1zm10 0v1a1 1 0 1 1-2 0v-1zM13.86 3a2.5 2.5 0 0 1 2.452 2.01l.197.99h.741a.75.75 0 0 1 .743.648L18 6.75a.75.75 0 0 1-.648.743l-.102.007h-.441l.112.56A1.5 1.5 0 0 1 18 9.5v4a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 2 13.5v-4a1.5 1.5 0 0 1 1.079-1.44l.111-.56h-.44a.75.75 0 0 1 0-1.5h.74l.198-.99A2.5 2.5 0 0 1 6.14 3zM6 10.5a1 1 0 1 0 0 2a1 1 0 0 0 0-2m8 0a1 1 0 1 0 0 2a1 1 0 0 0 0-2M13.86 4H6.14a1.5 1.5 0 0 0-1.471 1.206L4.109 8H15.89l-.559-2.794A1.5 1.5 0 0 0 13.861 4" />
    </svg>
  );
}

export function PiggyBankIcon({ size = 20 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
      <path d="m9.645 4.057l.184.02a4.5 4.5 0 0 0-.702 3.196c.156.989.915 1.6 1.595 1.88l3.043 1.26c.68.282 1.648.387 2.457-.201a4.5 4.5 0 0 0 1.485-1.86c.192.58.293 1.23.293 1.956c0 1.753-.535 2.982-1.09 3.779a5 5 0 0 1-.91.994v1.42a1.5 1.5 0 0 1-1.5 1.5h-1.384A1.12 1.12 0 0 1 12 16.883a.116.116 0 0 0-.116-.117h-1.768a.116.116 0 0 0-.116.117C10 17.5 9.5 18 8.884 18H7.5A1.5 1.5 0 0 1 6 16.5v-.538q-.072-.042-.157-.097c-.288-.187-.69-.498-1.199-1.014a6 6 0 0 1-1.202-1.79a.48.48 0 0 0-.334-.293A1.33 1.33 0 0 1 2 11.456V9.95c0-.63.455-1.168 1.076-1.272c.118-.02.249-.125.307-.303c.153-.466.448-1.155.99-1.705A6.6 6.6 0 0 1 6 5.476V3.162c0-.353.23-.603.48-.704s.581-.082.827.155c.288.278.685.627 1.115.916c.441.295.868.492 1.223.528M6.75 9.5a.75.75 0 1 0 0-1.5a.75.75 0 0 0 0 1.5m10.288-2.465l.004.006a3.5 3.5 0 0 1-1.408 2.362c-.429.312-.997.29-1.487.087l-3.042-1.26c-.47-.195-.874-.558-.979-1.05l-.012-.066a3.5 3.5 0 1 1 6.924-.079" />
    </svg>
  );
}

export function CalendarPlusIcon({ size = 18 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M8 2v4" />
      <path d="M16 2v4" />
      <path d="M21 13V6a2 2 0 0 0-2-2H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h8" />
      <path d="M3 10h18" />
      <path d="M16 19h6" />
      <path d="M19 16v6" />
    </svg>
  );
}
