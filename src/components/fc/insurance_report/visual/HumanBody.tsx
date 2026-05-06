import { View, Text, Image, Svg, Line } from '@react-pdf/renderer';
import { COLORS, FONT } from '../tokens';
import { DiseaseRiskGauge, CancerRiskBadge } from './RiskGauges';
import bodyFrontImage from '../../../../assets/body-front.png';
import type { DiseaseRisks, CancerRisks, RiskGrade5, RiskGrade8 } from '../../../../types/insurance_report';

/**
 * 인체 다이어그램 — INDEX3 종합분석(질병/암) 페이지에서 사용.
 *
 * 인체 일러스트: Wikimedia Commons "Human body diagrams" PNG (CC0 / Public Domain).
 * 943×1667 비율 — width 200pt 시 height ≈ 354pt.
 *
 * 레이아웃 (컨테이너 480 × 380):
 *  - 좌측 게이지 (x=0, w=50) + 라벨 (x=58, w=85, right-align)
 *  - 중앙 인체 이미지 (x=148, w=184, h=380)
 *  - 우측 라벨 (x=337, w=85, left-align) + 게이지 (x=430, w=50)
 */

// 컨테이너
const CONTAINER_W = 495;
const CONTAINER_H = 380;

// 인체 이미지 위치 (중앙)
const BODY_WIDTH = 203;
const BODY_HEIGHT = 360;
const BODY_LEFT = (CONTAINER_W - BODY_WIDTH) / 2;
const BODY_TOP = 10;

// 게이지·라벨 — 게이지가 라벨에 바로 붙음
const GAUGE_SIZE = 56;
const LABEL_WIDTH = 70;
const GAUGE_LABEL_GAP = 4;

// 좌측: [게이지][gap][라벨] — 묶음이 컨테이너 좌측 끝에서 시작
const GAUGE_LEFT_X = 0;
const LABEL_LEFT_X = GAUGE_LEFT_X + GAUGE_SIZE + GAUGE_LABEL_GAP;

// 우측: [라벨][gap][게이지] — 묶음이 컨테이너 우측 끝에서 끝남
const GAUGE_RIGHT_X = CONTAINER_W - GAUGE_SIZE;
const LABEL_RIGHT_X = GAUGE_RIGHT_X - GAUGE_LABEL_GAP - LABEL_WIDTH;

// 이미지 안 장기 좌표 (BODY_LEFT, BODY_TOP 기준의 상대 좌표 + 절대 변환)
// 이미지 비율: 943×1667. 내부 장기 위치 추정값.
function organPos(imgX: number, imgY: number): { x: number; y: number } {
  // imgX, imgY는 0~1 정규화된 좌표 (이미지 안에서 위치)
  return {
    x: BODY_LEFT + imgX * BODY_WIDTH,
    y: BODY_TOP + imgY * BODY_HEIGHT,
  };
}

interface ItemLayout {
  label: string;
  side: 'L' | 'R';
  rowY: number;
  /** 이미지 내 정규화 좌표 (0~1) */
  organX: number;
  organY: number;
  organColor?: string;
}

const MARKER_COLOR = COLORS.primary;

function ConnectorDot({ x, y, color = MARKER_COLOR }: { x: number; y: number; color?: string }) {
  return (
    <View style={{
      position: 'absolute', left: x - 4, top: y - 4, width: 8, height: 8, borderRadius: 4,
      backgroundColor: color,
      borderColor: 'white', borderWidth: 1,
    }} />
  );
}

const LINE_COLOR_DEFAULT = '#CBD5E1';

/** 8등급 → COLORS.risk 팔레트 (양호 → 고위험). 등급 없으면 회색. */
function colorForDiseaseGrade(grade?: RiskGrade8): string {
  if (!grade) return LINE_COLOR_DEFAULT;
  return COLORS.risk[grade];
}

/** 5등급 → COLORS.cancer 팔레트. */
function colorForCancerGrade(grade?: RiskGrade5): string {
  if (!grade) return LINE_COLOR_DEFAULT;
  return COLORS.cancer[grade];
}

/** 주의(caution) 이상 — 강조선이 두꺼워짐. */
function isHighlightedDiseaseGrade(grade?: RiskGrade8): boolean {
  return grade === 'caution' || grade === 'watch'
    || grade === 'warning' || grade === 'danger' || grade === 'critical';
}

function isHighlightedCancerGrade(grade?: RiskGrade5): boolean {
  return grade === 'caution' || grade === 'warning'
    || grade === 'danger' || grade === 'critical';
}

function lineWidthForGrade(isHighlight: boolean): number {
  return isHighlight ? 1.2 : 0.5;
}

/** 라벨 텍스트가 차지하는 대략적인 폭 (한글 1자 ~11pt 기준, LABEL_WIDTH 한도). */
function labelTextWidth(label: string): number {
  return Math.min(LABEL_WIDTH, label.length * 11);
}

/** 라인 시작 X 좌표 — 텍스트 끝에서 약간 띄움 (좌측: 우측 끝 / 우측: 좌측 끝). */
function lineStartX(side: 'L' | 'R', label: string): number {
  const tw = labelTextWidth(label);
  return side === 'L'
    ? LABEL_LEFT_X + tw + 3
    : LABEL_RIGHT_X + (LABEL_WIDTH - tw) - 3;
}

// ────── 9종 질병 layout ──────

// 9개 항목 5+4 레이아웃, rowY는 균등 간격
// 인체 정면 시점: 그림 좌측(organX < 0.5) = 본인 우측, 그림 우측(organX > 0.5) = 본인 좌측
const DISEASE_LAYOUT: ({ key: keyof DiseaseRisks } & ItemLayout)[] = [
  // 좌측 5개
  { key: 'cerebrovascular', label: '뇌혈관질환',  side: 'L', rowY: 4,   organX: 0.45, organY: 0.05,  organColor: '#F87171' },
  { key: 'hypertension',    label: '고혈압',       side: 'L', rowY: 70,  organX: 0.42, organY: 0.10,  organColor: '#F87171' },
  { key: 'ischemicHeart',   label: '허혈심장질환', side: 'L', rowY: 136, organX: 0.46, organY: 0.36,  organColor: '#F87171' },
  { key: 'diabetes',        label: '당뇨병',       side: 'L', rowY: 202, organX: 0.34, organY: 0.54,  organColor: '#F59E0B' },
  { key: 'hyperlipidemia',  label: '고지혈증',     side: 'L', rowY: 268, organX: 0.44, organY: 0.52,  organColor: '#FB923C' },
  // 우측 4개
  { key: 'dementia',        label: '치매',         side: 'R', rowY: 4,   organX: 0.55, organY: 0.06,  organColor: '#F87171' },
  { key: 'stroke',          label: '뇌졸중',       side: 'R', rowY: 70,  organX: 0.55, organY: 0.09,  organColor: '#F87171' },
  { key: 'acuteMI',         label: '급성심근경색', side: 'R', rowY: 136, organX: 0.49, organY: 0.38,  organColor: '#F87171' },
  { key: 'obesity',         label: '비만',         side: 'R', rowY: 202, organX: 0.70, organY: 0.60,  organColor: COLORS.primary },
];

interface HumanBody9DiseaseProps {
  diseases: DiseaseRisks;
}

export function HumanBody9Disease({ diseases }: HumanBody9DiseaseProps) {
  return (
    <View style={{ width: CONTAINER_W, height: CONTAINER_H, position: 'relative' }}>
      <Image
        src={bodyFrontImage}
        style={{ position: 'absolute', left: BODY_LEFT, top: BODY_TOP, width: BODY_WIDTH, height: BODY_HEIGHT, objectFit: 'contain' }}
      />

      {/* connector 라인 (라벨 끝 → 인체 내 장기 위치) */}
      <Svg
        viewBox={`0 0 ${CONTAINER_W} ${CONTAINER_H}`}
        style={{ position: 'absolute', top: 0, left: 0, width: CONTAINER_W, height: CONTAINER_H }}
      >
        {DISEASE_LAYOUT.map((it) => {
          const item = diseases[it.key];
          if (!item) return null;
          const startX = lineStartX(it.side, it.label);
          const startY = it.rowY + GAUGE_SIZE / 2;
          const pos = organPos(it.organX, it.organY);
          const color = colorForDiseaseGrade(item.grade);
          const highlight = isHighlightedDiseaseGrade(item.grade);
          return (
            <Line
              key={`line-${it.key as string}`}
              x1={startX.toString()} y1={startY.toString()}
              x2={pos.x.toString()} y2={pos.y.toString()}
              stroke={color}
              strokeWidth={lineWidthForGrade(highlight).toString()}
            />
          );
        })}
      </Svg>

      {DISEASE_LAYOUT.map((it) => {
        const item = diseases[it.key];
        if (!item) return null;
        const gaugeX = it.side === 'L' ? GAUGE_LEFT_X : GAUGE_RIGHT_X;
        const labelX = it.side === 'L' ? LABEL_LEFT_X : LABEL_RIGHT_X;
        const pos = organPos(it.organX, it.organY);
        const dotColor = colorForDiseaseGrade(item.grade);
        return (
          <View key={it.key as string}>
            <ConnectorDot x={pos.x} y={pos.y} color={dotColor} />
            <View style={{ position: 'absolute', top: it.rowY, left: gaugeX }}>
              <DiseaseRiskGauge grade={item.grade} relativeRisk={item.relativeRisk} size={GAUGE_SIZE} />
            </View>
            <View style={{
              position: 'absolute',
              top: it.rowY,
              left: labelX,
              width: LABEL_WIDTH,
              height: GAUGE_SIZE,
              justifyContent: 'center',
            }}>
              <Text style={{
                fontSize: 11, color: COLORS.text, fontWeight: FONT.weight.bold,
                textAlign: it.side === 'L' ? 'left' : 'right',
              }}>
                {it.label}
              </Text>
            </View>
          </View>
        );
      })}
    </View>
  );
}

// ────── 10종 암 layout ──────

// 10개 항목 5+5 레이아웃, rowY는 균등 간격
// 그림 좌측(organX < 0.5) = 본인 우측. 간/담낭은 본인 우측이라 그림 좌측에.
const CANCER_LAYOUT: ({ key: keyof CancerRisks } & ItemLayout)[] = [
  // 좌측 5개 — 본인 우측 장기 위주
  { key: 'lung',       label: '폐암',     side: 'L', rowY: 4,   organX: 0.40, organY: 0.34, organColor: '#94A3B8' },
  { key: 'liver',      label: '간암',     side: 'L', rowY: 68,  organX: 0.46, organY: 0.50, organColor: '#FB923C' },
  { key: 'gallbladder',label: '담낭암',   side: 'L', rowY: 132, organX: 0.34, organY: 0.54, organColor: '#FB923C' }, // 더 왼쪽 + 살짝 아래
  { key: 'pancreas',   label: '췌장암',   side: 'L', rowY: 196, organX: 0.50, organY: 0.54, organColor: '#F59E0B' },
  { key: 'prostate',   label: '전립선암', side: 'L', rowY: 260, organX: 0.44, organY: 0.78, organColor: '#94A3B8' }, // 약간 밑
  // 우측 5개 — 본인 좌측 장기 위주
  { key: 'thyroid',    label: '갑상선암', side: 'R', rowY: 4,   organX: 0.50, organY: 0.26, organColor: '#94A3B8' }, // 살짝 더 아래
  { key: 'stomach',    label: '위암',     side: 'R', rowY: 68,  organX: 0.58, organY: 0.50, organColor: '#94A3B8' },
  { key: 'kidney',     label: '신장암',   side: 'R', rowY: 132, organX: 0.64, organY: 0.64, organColor: '#94A3B8' }, // 살짝 좌하단
  { key: 'colon',      label: '대장암',   side: 'R', rowY: 196, organX: 0.50, organY: 0.70, organColor: '#94A3B8' }, // 더 밑 + 왼쪽
  { key: 'bladder',    label: '방광암',   side: 'R', rowY: 260, organX: 0.48, organY: 0.76, organColor: '#94A3B8' },
];

interface HumanBody10CancerProps {
  cancers: CancerRisks;
}

export function HumanBody10Cancer({ cancers }: HumanBody10CancerProps) {
  return (
    <View style={{ width: CONTAINER_W, height: CONTAINER_H, position: 'relative' }}>
      <Image
        src={bodyFrontImage}
        style={{ position: 'absolute', left: BODY_LEFT, top: BODY_TOP, width: BODY_WIDTH, height: BODY_HEIGHT, objectFit: 'contain' }}
      />

      {/* connector 라인 (라벨 끝 → 인체 내 장기 위치) */}
      <Svg
        viewBox={`0 0 ${CONTAINER_W} ${CONTAINER_H}`}
        style={{ position: 'absolute', top: 0, left: 0, width: CONTAINER_W, height: CONTAINER_H }}
      >
        {CANCER_LAYOUT.map((it) => {
          const item = cancers[it.key];
          if (!item) return null;
          const startX = lineStartX(it.side, it.label);
          const startY = it.rowY + GAUGE_SIZE / 2;
          const pos = organPos(it.organX, it.organY);
          const color = colorForCancerGrade(item.grade);
          const highlight = isHighlightedCancerGrade(item.grade);
          return (
            <Line
              key={`line-${it.key as string}`}
              x1={startX.toString()} y1={startY.toString()}
              x2={pos.x.toString()} y2={pos.y.toString()}
              stroke={color}
              strokeWidth={lineWidthForGrade(highlight).toString()}
            />
          );
        })}
      </Svg>

      {CANCER_LAYOUT.map((it) => {
        const item = cancers[it.key];
        if (!item) return null;
        const gaugeX = it.side === 'L' ? GAUGE_LEFT_X : GAUGE_RIGHT_X;
        const labelX = it.side === 'L' ? LABEL_LEFT_X : LABEL_RIGHT_X;
        const pos = organPos(it.organX, it.organY);
        const dotColor = colorForCancerGrade(item.grade);
        return (
          <View key={it.key as string}>
            <ConnectorDot x={pos.x} y={pos.y} color={dotColor} />
            <View style={{ position: 'absolute', top: it.rowY, left: gaugeX }}>
              <CancerRiskBadge grade={item.grade} relativeRisk={item.relativeRisk} size={GAUGE_SIZE} />
            </View>
            <View style={{
              position: 'absolute',
              top: it.rowY,
              left: labelX,
              width: LABEL_WIDTH,
              height: GAUGE_SIZE,
              justifyContent: 'center',
            }}>
              <Text style={{
                fontSize: 11, color: COLORS.text, fontWeight: FONT.weight.bold,
                textAlign: it.side === 'L' ? 'left' : 'right',
              }}>
                {it.label}
              </Text>
            </View>
          </View>
        );
      })}
    </View>
  );
}
