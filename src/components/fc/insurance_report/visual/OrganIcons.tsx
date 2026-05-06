import { Svg, Path, G, Circle, Line } from '@react-pdf/renderer';
import { COLORS } from '../tokens';

/**
 * 5장기 + 추가 아이콘 SVG. INDEX2 장기 카드 / INDEX3 인체 다이어그램에서 사용.
 * 단순화된 outline 스타일.
 */

const STROKE = '#94A3B8'; // slate-400
const FILL = '#F1F5F9';   // slate-100
const ACCENT = COLORS.primary;

interface IconProps { size?: number; }

// ────── 심장 ──────
export function HeartIcon({ size = 36 }: IconProps) {
  return (
    <Svg viewBox="0 0 100 100" style={{ width: size, height: size }}>
      <Path
        d="M50 80 C 35 65, 15 55, 15 35 C 15 22, 28 15, 38 22 C 42 25, 46 28, 50 32 C 54 28, 58 25, 62 22 C 72 15, 85 22, 85 35 C 85 55, 65 65, 50 80 Z"
        fill={FILL} stroke={STROKE} strokeWidth="1.5"
      />
      {/* 동맥/대동맥 라인 */}
      <Path d="M40 32 Q 45 38, 50 38 Q 55 38, 60 32" stroke={STROKE} strokeWidth="1" fill="none" />
    </Svg>
  );
}

// ────── 신장 ──────
export function KidneyIcon({ size = 36 }: IconProps) {
  return (
    <Svg viewBox="0 0 100 100" style={{ width: size, height: size }}>
      {/* 좌측 신장 */}
      <Path
        d="M25 30 C 18 30, 13 40, 13 55 C 13 72, 22 82, 32 80 C 42 78, 42 65, 38 55 C 42 45, 38 30, 25 30 Z"
        fill={FILL} stroke={STROKE} strokeWidth="1.5"
      />
      {/* 우측 신장 */}
      <Path
        d="M75 30 C 82 30, 87 40, 87 55 C 87 72, 78 82, 68 80 C 58 78, 58 65, 62 55 C 58 45, 62 30, 75 30 Z"
        fill={FILL} stroke={STROKE} strokeWidth="1.5"
      />
      <Circle cx="28" cy="55" r="2" fill={STROKE} />
      <Circle cx="72" cy="55" r="2" fill={STROKE} />
    </Svg>
  );
}

// ────── 간 ──────
export function LiverIcon({ size = 36 }: IconProps) {
  return (
    <Svg viewBox="0 0 100 100" style={{ width: size, height: size }}>
      <Path
        d="M15 40 C 15 28, 30 20, 50 22 C 75 22, 90 30, 88 50 C 88 65, 75 75, 55 75 C 35 75, 15 65, 15 40 Z"
        fill={FILL} stroke={STROKE} strokeWidth="1.5"
      />
      {/* 분리 선 (좌엽/우엽) */}
      <Line x1="55" y1="22" x2="55" y2="60" stroke={STROKE} strokeWidth="1" />
      <Path d="M48 35 Q 55 38, 60 35" stroke={STROKE} strokeWidth="0.8" fill="none" />
    </Svg>
  );
}

// ────── 췌장 ──────
export function PancreasIcon({ size = 36 }: IconProps) {
  return (
    <Svg viewBox="0 0 100 100" style={{ width: size, height: size }}>
      <Path
        d="M10 55 C 25 45, 45 50, 60 55 C 75 60, 90 55, 92 48 C 90 60, 75 65, 60 65 C 45 65, 25 65, 10 60 Z"
        fill={FILL} stroke={STROKE} strokeWidth="1.5"
      />
      <Circle cx="80" cy="55" r="6" fill={FILL} stroke={STROKE} strokeWidth="1.5" />
      <Path d="M20 58 Q 30 55, 40 58" stroke={STROKE} strokeWidth="0.8" fill="none" />
    </Svg>
  );
}

// ────── 비만체형 (줄자) ──────
export function WaistIcon({ size = 36 }: IconProps) {
  return (
    <Svg viewBox="0 0 100 100" style={{ width: size, height: size }}>
      {/* 줄자 양 끝 */}
      <Path d="M15 40 L 15 60 L 85 60 L 85 40 Z" fill={FILL} stroke={STROKE} strokeWidth="1.5" />
      {/* 눈금 */}
      {[20, 30, 40, 50, 60, 70, 80].map((x) => (
        <Line key={x} x1={x.toString()} y1="40" x2={x.toString()} y2={x === 50 ? '52' : '46'} stroke={STROKE} strokeWidth="0.8" />
      ))}
      {/* 0 표기 */}
      <Circle cx="15" cy="50" r="5" fill={FILL} stroke={STROKE} strokeWidth="1.5" />
      <Circle cx="15" cy="50" r="2" fill={STROKE} />
    </Svg>
  );
}

// ────── 약물 (Pill) ──────
export function PillIcon({ size = 18, on = false }: IconProps & { on?: boolean }) {
  const color = on ? ACCENT : '#CBD5E1';
  return (
    <Svg viewBox="0 0 100 100" style={{ width: size, height: size }}>
      <Path
        d="M30 35 Q 30 20, 50 20 Q 70 20, 70 35 L 70 65 Q 70 80, 50 80 Q 30 80, 30 65 Z"
        fill="white" stroke={color} strokeWidth="6"
      />
      <Line x1="30" y1="50" x2="70" y2="50" stroke={color} strokeWidth="6" />
    </Svg>
  );
}

void G;
