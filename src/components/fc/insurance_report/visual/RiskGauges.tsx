import { Svg, Circle, Path, G, Line } from '@react-pdf/renderer';
import { View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from '../tokens';
import type { RiskGrade5, RiskGrade8 } from '../../../../types/insurance_report';

/**
 * 인슈에이지 위험도 표기용 SVG 게이지 컴포넌트들.
 *  - DiseaseRiskGauge (8등급, 작은 도넛 + 등급 + %)
 *  - CancerRiskBadge (5등급, 작은 원형 + 등급 + %)
 *  - BioAgeDonut (큰 도넛, ±15세, 화살표 마커)
 *  - SemicircleGauge (반원 색 segments, 노화등수/노화속도/기대수명)
 */

// ──────────────── 헬퍼 ────────────────

/** 12시에서 시작해 시계방향으로 ratio (0~1)만큼 호 path 반환. */
function makeArcPath(cx: number, cy: number, r: number, ratio: number): string | null {
  if (ratio <= 0) return null;
  const safe = Math.min(0.9999, ratio);
  const angle = safe * 360;
  const rad = ((angle - 90) * Math.PI) / 180;
  const x = cx + r * Math.cos(rad);
  const y = cy + r * Math.sin(rad);
  const largeArc = angle > 180 ? 1 : 0;
  return `M ${cx} ${cy - r} A ${r} ${r} 0 ${largeArc} 1 ${x} ${y}`;
}

// ──────────────── DiseaseRiskGauge ────────────────

const DISEASE_GRADE_COLORS: Record<RiskGrade8, string> = {
  safe: COLORS.risk.safe,
  normal: COLORS.risk.normal,
  interest: COLORS.risk.interest,
  caution: COLORS.risk.caution,
  watch: COLORS.risk.watch,
  warning: COLORS.risk.warning,
  danger: COLORS.risk.danger,
  critical: COLORS.risk.critical,
};

const DISEASE_GRADE_LABEL: Record<RiskGrade8, string> = {
  safe: '양호', normal: '보통', interest: '관심', caution: '주의',
  watch: '경계', warning: '경고', danger: '위험', critical: '고위험',
};

interface DiseaseRiskGaugeProps {
  grade: RiskGrade8;
  /** -1 ~ +inf. 표시: -27% (양호), +54% (고위험) */
  relativeRisk: number;
  /** 게이지 직경 (pt) */
  size?: number;
}

export function DiseaseRiskGauge({ grade, relativeRisk, size = 50 }: DiseaseRiskGaugeProps) {
  const color = DISEASE_GRADE_COLORS[grade];
  // 호 비율: |rr|이 클수록 호가 많이 채워짐. 0.1~1.0 매핑.
  const fillRatio = Math.min(1, Math.abs(relativeRisk) + 0.1);
  const arcPath = makeArcPath(50, 50, 40, fillRatio);
  const pctText = (relativeRisk >= 0 ? '+' : '') + (relativeRisk * 100).toFixed(0) + '%';

  return (
    <View style={{ width: size, height: size, position: 'relative' }}>
      <Svg viewBox="0 0 100 100" style={{ width: size, height: size }}>
        {/* 배경 원 */}
        <Circle cx="50" cy="50" r="40" stroke={COLORS.bgTertiary} strokeWidth="6" fill="none" />
        {/* 등급별 호 (Path 기반) */}
        {arcPath && (
          <Path d={arcPath} stroke={color} strokeWidth="6" fill="none" strokeLinecap="round" />
        )}
      </Svg>
      <View style={{
        position: 'absolute', top: 0, left: 0, right: 0, bottom: 0,
        alignItems: 'center', justifyContent: 'center',
      }}>
        <Text style={{ fontSize: size * 0.18, fontWeight: FONT.weight.bold, color }}>
          {DISEASE_GRADE_LABEL[grade]}
        </Text>
        <Text style={{ fontSize: size * 0.16, color: COLORS.text, marginTop: 1 }}>{pctText}</Text>
      </View>
    </View>
  );
}

// ──────────────── CancerRiskBadge ────────────────

const CANCER_GRADE_COLORS: Record<RiskGrade5, string> = {
  safe: COLORS.cancer.safe,
  caution: COLORS.cancer.caution,
  warning: COLORS.cancer.warning,
  danger: COLORS.cancer.danger,
  critical: COLORS.cancer.critical,
};

const CANCER_GRADE_LABEL: Record<RiskGrade5, string> = {
  safe: '양호', caution: '주의', warning: '경고', danger: '위험', critical: '고위험',
};

export function CancerRiskBadge({ grade, relativeRisk, size = 50 }: { grade: RiskGrade5; relativeRisk: number; size?: number }) {
  const color = CANCER_GRADE_COLORS[grade];
  const fillRatio = Math.min(1, Math.abs(relativeRisk) + 0.1);
  const arcPath = makeArcPath(50, 50, 40, fillRatio);
  const pctText = (relativeRisk >= 0 ? '+' : '') + (relativeRisk * 100).toFixed(0) + '%';
  const isHighRisk = grade === 'danger' || grade === 'critical';

  return (
    <View style={{ width: size, height: size, position: 'relative' }}>
      <Svg viewBox="0 0 100 100" style={{ width: size, height: size }}>
        {isHighRisk ? (
          <Circle cx="50" cy="50" r="40" fill={color} />
        ) : (
          <>
            <Circle cx="50" cy="50" r="40" stroke={COLORS.bgTertiary} strokeWidth="6" fill="none" />
            {arcPath && (
              <Path d={arcPath} stroke={color} strokeWidth="6" fill="none" strokeLinecap="round" />
            )}
          </>
        )}
      </Svg>
      <View style={{
        position: 'absolute', top: 0, left: 0, right: 0, bottom: 0,
        alignItems: 'center', justifyContent: 'center',
      }}>
        <Text style={{
          fontSize: size * 0.18,
          fontWeight: FONT.weight.bold,
          color: isHighRisk ? COLORS.textOnPrimary : color,
        }}>
          {CANCER_GRADE_LABEL[grade]}
        </Text>
        <Text style={{
          fontSize: size * 0.16,
          color: isHighRisk ? COLORS.textOnPrimary : COLORS.text,
          marginTop: 1,
        }}>{pctText}</Text>
      </View>
    </View>
  );
}

// ──────────────── BioAgeDonut ────────────────

interface BioAgeDonutProps {
  /** 생체나이 (세) */
  biologicalAge: number;
  /** 주민등록 나이 (세) */
  chronologicalAge: number;
  /** 차이 (BA - CA), 음수면 좋음 */
  difference: number;
  /** 직경 (pt) */
  size?: number;
}

export function BioAgeDonut({ biologicalAge, chronologicalAge, difference, size = 280 }: BioAgeDonutProps) {
  // ±15세 범위. 15가지 segments? 각 5등분 = 6 segments씩 위/아래.
  // 위쪽 (좋음): 틸/연두 그라데이션
  // 아래쪽 (나쁨): 주황/빨강 그라데이션
  // 화살표 마커 위치: difference에 따라 -15(좌측 상단)부터 +15(좌측 하단)까지

  // ±15세 → 각 분할 (3세 단위 → 10 segments)
  const segments = [
    { range: -15, color: COLORS.risk.safe },
    { range: -12, color: COLORS.risk.safe },
    { range: -9,  color: COLORS.risk.normal },
    { range: -6,  color: COLORS.risk.normal },
    { range: -3,  color: COLORS.risk.interest },
    { range: 0,   color: COLORS.bgTertiary },
    { range: 3,   color: COLORS.risk.caution },
    { range: 6,   color: COLORS.risk.watch },
    { range: 9,   color: COLORS.risk.warning },
    { range: 12,  color: COLORS.risk.danger },
    { range: 15,  color: COLORS.risk.critical },
  ];

  // 도넛: 360°를 -15~+15 (30 단위)에 매핑. 0이 위(12시).
  // 시계방향: 0 → +15 (하단 우측을 거쳐), 반시계방향: 0 → -15 (좌측 상단)
  const cx = 100, cy = 100;
  const r_outer = 90, r_inner = 70;

  // -15세 → -180°(좌), 0 → -90°(상), +15 → 0°(우), 또는 단순히
  // -15 ~ +15 → -180° ~ +180° (한 바퀴) 매핑
  function angleFor(v: number): number {
    return (v / 15) * 180 - 90; // -15 → -270, 0 → -90, 15 → +90
  }

  function arcPath(startVal: number, endVal: number) {
    const start = (angleFor(startVal) * Math.PI) / 180;
    const end = (angleFor(endVal) * Math.PI) / 180;
    const x1 = cx + r_outer * Math.cos(start);
    const y1 = cy + r_outer * Math.sin(start);
    const x2 = cx + r_outer * Math.cos(end);
    const y2 = cy + r_outer * Math.sin(end);
    const x3 = cx + r_inner * Math.cos(end);
    const y3 = cy + r_inner * Math.sin(end);
    const x4 = cx + r_inner * Math.cos(start);
    const y4 = cy + r_inner * Math.sin(start);
    const largeArc = Math.abs(endVal - startVal) > 15 ? 1 : 0;
    return `M${x1},${y1} A${r_outer},${r_outer} 0 ${largeArc} 1 ${x2},${y2} L${x3},${y3} A${r_inner},${r_inner} 0 ${largeArc} 0 ${x4},${y4} Z`;
  }

  // 화살표 위치: difference clamp
  const clampedDiff = Math.max(-15, Math.min(15, difference));
  const markerAngle = (angleFor(clampedDiff) * Math.PI) / 180;
  const markerX = cx + (r_outer + 5) * Math.cos(markerAngle);
  const markerY = cy + (r_outer + 5) * Math.sin(markerAngle);
  const markerInnerX = cx + (r_inner - 5) * Math.cos(markerAngle);
  const markerInnerY = cy + (r_inner - 5) * Math.sin(markerAngle);

  return (
    <View style={{ width: size, height: size, position: 'relative' }}>
      <Svg viewBox="0 0 200 200" style={{ width: size, height: size }}>
        {/* segments */}
        {segments.slice(0, -1).map((seg, i) => (
          <Path key={i} d={arcPath(seg.range, segments[i + 1].range)} fill={seg.color} opacity="0.5" />
        ))}
        {/* 화살표 마커 (선) */}
        <Line
          x1={markerInnerX.toString()} y1={markerInnerY.toString()}
          x2={markerX.toString()} y2={markerY.toString()}
          stroke={COLORS.text} strokeWidth="2"
        />
        <Circle cx={markerX} cy={markerY} r="5" fill={COLORS.text} />
      </Svg>
      {/* 중앙 텍스트 */}
      <View style={{
        position: 'absolute', top: 0, left: 0, right: 0, bottom: 0,
        alignItems: 'center', justifyContent: 'center',
      }}>
        <Text style={{ fontSize: size * 0.045, color: COLORS.textSecondary }}>고객님의 생체나이</Text>
        <Text style={{ fontSize: size * 0.13, fontWeight: FONT.weight.extrabold, color: COLORS.risk.warning, marginVertical: 4 }}>
          {biologicalAge}<Text style={{ fontSize: size * 0.06, fontWeight: FONT.weight.semibold }}> 세</Text>
        </Text>
        <Text style={{ fontSize: size * 0.04, color: COLORS.textSecondary, marginTop: 6 }}>
          주민등록 나이 <Text style={{ fontWeight: FONT.weight.bold, color: COLORS.text }}>{chronologicalAge}세</Text>보다
        </Text>
        <Text style={{ fontSize: size * 0.08, fontWeight: FONT.weight.bold, color: difference < 0 ? COLORS.primary : COLORS.risk.danger, marginTop: 2 }}>
          {difference >= 0 ? '+' : ''}{difference}<Text style={{ fontSize: size * 0.05 }}> 세</Text>
        </Text>
      </View>
      {/* 좌상단 0세 표시 (12시 방향) */}
      <View style={{ position: 'absolute', top: 0, left: 0, right: 0, alignItems: 'center' }}>
        <Text style={{ fontSize: 9, color: COLORS.textMuted }}>0</Text>
      </View>
      {/* 좌측 -15 표시 (9시 방향) */}
      <View style={{ position: 'absolute', left: 0, top: '48%' }}>
        <Text style={{ fontSize: 9, color: COLORS.textMuted }}>-15</Text>
      </View>
      {/* 하단 ±15 (6시) */}
      <View style={{ position: 'absolute', bottom: 0, left: 0, right: 0, alignItems: 'center' }}>
        <Text style={{ fontSize: 9, color: COLORS.textMuted }}>±15</Text>
      </View>
      {/* 우측 +15 (3시) */}
      <View style={{ position: 'absolute', right: 0, top: '48%' }}>
        <Text style={{ fontSize: 9, color: COLORS.textMuted }}>+15</Text>
      </View>
    </View>
  );
}

// ──────────────── SemicircleGauge ────────────────

interface SemicircleGaugeProps {
  /** 0~max 범위의 값 (현재는 표시 안 함, markerPosition만 사용) */
  value?: number;
  /** 표시 색 segments. 좌측(작음 = 위험) → 우측(큼 = 좋음) 순으로. */
  segments?: { color: string; ratio: number }[];
  /** 메인 큰 텍스트 (예: "85.5세", "25등") */
  centerLabel: string;
  /** 메인 텍스트 단위 (작게) */
  centerUnit?: string;
  /** 부연 (예: "김종완 님의 기대수명") */
  subLabel?: string;
  /** 좌측 라벨 (작음) */
  leftLabel?: string;
  /** 우측 라벨 (큼) */
  rightLabel?: string;
  /** 게이지 폭 (pt) */
  width?: number;
  /** 화살표 위치 0~1 (좌→우) */
  markerPosition: number;
}

const DEFAULT_SEMICIRCLE_SEGMENTS = [
  { color: COLORS.risk.critical, ratio: 1 },
  { color: COLORS.risk.danger, ratio: 1 },
  { color: COLORS.risk.warning, ratio: 1 },
  { color: COLORS.risk.watch, ratio: 1 },
  { color: COLORS.risk.caution, ratio: 1 },
  { color: COLORS.risk.interest, ratio: 1 },
  { color: COLORS.risk.normal, ratio: 1 },
  { color: COLORS.risk.safe, ratio: 1 },
];

export function SemicircleGauge({
  segments = DEFAULT_SEMICIRCLE_SEGMENTS,
  centerLabel,
  centerUnit,
  subLabel,
  leftLabel,
  rightLabel,
  width = 200,
  markerPosition,
}: SemicircleGaugeProps) {
  const cx = 100, cy = 100;
  const r_outer = 85, r_inner = 65;
  const totalRatio = segments.reduce((s, x) => s + x.ratio, 0);

  // 반원: -180° (좌) → 0° (우)
  let acc = 0;
  const paths: { d: string; color: string }[] = [];
  for (const seg of segments) {
    const startAng = -180 + (acc / totalRatio) * 180;
    const endAng = -180 + ((acc + seg.ratio) / totalRatio) * 180;
    acc += seg.ratio;

    const sRad = (startAng * Math.PI) / 180;
    const eRad = (endAng * Math.PI) / 180;
    const x1 = cx + r_outer * Math.cos(sRad);
    const y1 = cy + r_outer * Math.sin(sRad);
    const x2 = cx + r_outer * Math.cos(eRad);
    const y2 = cy + r_outer * Math.sin(eRad);
    const x3 = cx + r_inner * Math.cos(eRad);
    const y3 = cy + r_inner * Math.sin(eRad);
    const x4 = cx + r_inner * Math.cos(sRad);
    const y4 = cy + r_inner * Math.sin(sRad);
    paths.push({
      d: `M${x1},${y1} A${r_outer},${r_outer} 0 0 1 ${x2},${y2} L${x3},${y3} A${r_inner},${r_inner} 0 0 0 ${x4},${y4} Z`,
      color: seg.color,
    });
  }

  // 화살표 마커
  const markerAng = -180 + Math.max(0, Math.min(1, markerPosition)) * 180;
  const mRad = (markerAng * Math.PI) / 180;
  const mTipX = cx + (r_outer - 5) * Math.cos(mRad);
  const mTipY = cy + (r_outer - 5) * Math.sin(mRad);

  const height = width * 0.65;

  return (
    <View style={{ width, height, position: 'relative' }}>
      <Svg viewBox="0 0 200 130" style={{ width, height }}>
        {paths.map((p, i) => (
          <Path key={i} d={p.d} fill={p.color} />
        ))}
        {/* 화살표 (단순 삼각형) */}
        <Path
          d={`M${mTipX},${mTipY - 6} L${mTipX - 4},${mTipY - 14} L${mTipX + 4},${mTipY - 14} Z`}
          fill={COLORS.text}
        />
      </Svg>
      {/* 중앙 텍스트 */}
      <View style={{
        position: 'absolute', top: '38%', left: 0, right: 0, alignItems: 'center',
      }}>
        <Text style={{ fontSize: width * 0.16, fontWeight: FONT.weight.extrabold, color: COLORS.text }}>
          {centerLabel}
          {centerUnit && (
            <Text style={{ fontSize: width * 0.08, fontWeight: FONT.weight.semibold }}> {centerUnit}</Text>
          )}
        </Text>
        {subLabel && (
          <Text style={{ fontSize: width * 0.05, color: COLORS.textSecondary, marginTop: 2 }}>{subLabel}</Text>
        )}
      </View>
      {/* 좌우 라벨 */}
      {leftLabel && (
        <Text style={{
          position: 'absolute', bottom: 4, left: 6,
          fontSize: width * 0.05, color: COLORS.textMuted,
        }}>{leftLabel}</Text>
      )}
      {rightLabel && (
        <Text style={{
          position: 'absolute', bottom: 4, right: 6,
          fontSize: width * 0.05, color: COLORS.textMuted,
        }}>{rightLabel}</Text>
      )}
    </View>
  );
}

// G 사용 표시 (lint)
void G;
const _styles = StyleSheet.create({});
void _styles;
