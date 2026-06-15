import { Page, View, Text, StyleSheet } from '@react-pdf/renderer';
import { COLORS, FONT } from './tokens';
import { SectionHeader, CustomerStrip } from './PageChrome';
import { COVERAGE_MATRIX, computeJoinedAmounts, matrixKey } from './coverage-matrix';
import { computeRecommendations } from './coverage-recommend';
import {
  MONTHLY_PRODUCTS,
  MATRIX_TO_PRODUCT_CATEGORY,
  getNewProducts,
  type MonthlyProduct,
  type ProductCategory,
} from './monthly-products-data';
import type { CustomerInfo, InsuranceReport } from '../../../types/insurance_report';

/**
 * 이달의 추천 상품 — 두 페이지 구성:
 *  - 1페이지: 보장 갭 매칭 추천 (사용자 부족 영역 우선) 3개
 *  - 2페이지: 이달의 신상품 라인업 (5월 출시) 2열 그리드
 *
 * 데이터 출처: 메가라이프 5월 메가상품전략 (2026.05.04 배포).
 */

interface Props {
  customer: CustomerInfo;
  report: InsuranceReport;
}

const PRIMARY_PAGE_LIMIT = 3; // 1페이지 갭 매칭 카드 수
const NEW_GRID_LIMIT = 8;     // 2페이지 신상품 카드 수

const styles = StyleSheet.create({
  page: {
    backgroundColor: COLORS.bgPrimary,
    fontFamily: FONT.family,
    color: COLORS.text,
    paddingTop: 50,
    paddingBottom: 50,
  },
  body: { marginTop: 22, marginHorizontal: 50 },

  // 안내 박스
  notice: {
    backgroundColor: COLORS.primarySubtle,
    borderLeft: `2pt solid ${COLORS.primary}`,
    paddingVertical: 10,
    paddingHorizontal: 14,
    marginBottom: 18,
  },
  noticeTitle: {
    fontSize: 10, color: COLORS.primary, fontWeight: FONT.weight.bold, marginBottom: 4,
  },
  noticeText: {
    fontSize: 9, color: COLORS.textSecondary, lineHeight: 1.6,
  },

  // 섹션 타이틀
  sectionLabel: {
    flexDirection: 'row',
    alignItems: 'center',
    marginTop: 4,
    marginBottom: 12,
  },
  sectionLabelBar: {
    width: 3, height: 14, backgroundColor: COLORS.primary, marginRight: 8,
  },
  sectionLabelText: {
    fontSize: 13, fontWeight: FONT.weight.bold, color: COLORS.text,
  },
  sectionLabelHint: {
    marginLeft: 'auto',
    fontSize: 8.5,
    color: COLORS.textMuted,
  },

  // 메인 카드 (갭 매칭)
  card: {
    border: `0.5pt solid ${COLORS.borderDark}`,
    borderRadius: 6,
    paddingVertical: 14,
    paddingHorizontal: 18,
    marginBottom: 12,
  },
  cardHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 10,
    gap: 8,
  },
  badge: {
    backgroundColor: COLORS.primary,
    paddingVertical: 3,
    paddingHorizontal: 9,
    borderRadius: 10,
  },
  badgeNew: {
    backgroundColor: COLORS.status.danger,
  },
  badgeText: {
    fontSize: 9,
    color: COLORS.textOnPrimary,
    fontWeight: FONT.weight.bold,
    letterSpacing: 0.4,
  },
  productName: {
    fontSize: 13,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    flex: 1,
  },
  insurer: {
    fontSize: 9,
    color: COLORS.textSecondary,
    fontWeight: FONT.weight.semibold,
  },
  highlight: {
    fontSize: 11,
    color: COLORS.primary,
    fontWeight: FONT.weight.semibold,
    lineHeight: 1.6,
    marginBottom: 4,
  },
  premiumLine: {
    fontSize: 9.5,
    color: COLORS.text,
    fontWeight: FONT.weight.semibold,
    marginBottom: 8,
  },
  feature: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    marginBottom: 4,
  },
  featureBullet: {
    width: 3, height: 3, borderRadius: 1.5,
    backgroundColor: COLORS.textSecondary,
    marginTop: 6, marginRight: 8,
  },
  featureText: {
    flex: 1,
    fontSize: 9.5,
    color: COLORS.textSecondary,
    lineHeight: 1.6,
  },

  // 신상품 — 2열 그리드 카드
  newGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    marginHorizontal: -5,
  },
  newCardWrap: {
    width: '50%',
    paddingHorizontal: 5,
    marginBottom: 10,
  },
  newCard: {
    border: `0.5pt solid ${COLORS.border}`,
    borderRadius: 6,
    paddingVertical: 12,
    paddingHorizontal: 14,
    backgroundColor: COLORS.bgSecondary,
  },
  newCardHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 6,
    gap: 6,
  },
  newCardCompany: {
    fontSize: 9,
    color: COLORS.textSecondary,
    fontWeight: FONT.weight.semibold,
  },
  newCardDate: {
    marginLeft: 'auto',
    fontSize: 8,
    color: COLORS.textMuted,
  },
  newCardName: {
    fontSize: 11.5,
    fontWeight: FONT.weight.bold,
    color: COLORS.text,
    marginBottom: 6,
    lineHeight: 1.4,
  },
  newCardHighlight: {
    fontSize: 9,
    color: COLORS.primary,
    fontWeight: FONT.weight.semibold,
    lineHeight: 1.55,
    marginBottom: 6,
  },
  newCardFeature: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    marginBottom: 3,
  },
  newCardBullet: {
    width: 2.5, height: 2.5, borderRadius: 1.25,
    backgroundColor: COLORS.textMuted,
    marginTop: 5, marginRight: 6,
  },
  newCardFeatureText: {
    flex: 1,
    fontSize: 8.5,
    color: COLORS.textSecondary,
    lineHeight: 1.5,
  },

  // 빈 상태
  empty: {
    border: `0.5pt dashed ${COLORS.border}`,
    borderRadius: 4,
    paddingVertical: 22,
    alignItems: 'center',
    marginBottom: 14,
  },
  emptyText: {
    fontSize: 9.5,
    color: COLORS.textMuted,
  },

  footnote: {
    marginTop: 10,
    fontSize: 8,
    color: COLORS.textMuted,
    lineHeight: 1.6,
  },
});

export default function RecommendedProductsPage({ customer, report }: Props) {
  const matched = pickGapMatchedProducts(report).slice(0, PRIMARY_PAGE_LIMIT);
  const newProducts = getNewProducts().slice(0, NEW_GRID_LIMIT);

  return (
    <>
      {/* 1페이지 — 보장 갭 매칭 추천 */}
      <Page size="A4" style={styles.page}>
        <SectionHeader
          titleKo="이번달 추천 상품"
          titleEn="Monthly Recommended Products"
          fixed={false}
          paddingTop={0}
        />

        <View style={styles.body}>
          {/* 현재 부족한 보장 — 추천 안내 위 */}
          <ShortageTable report={report} />

          <View style={styles.notice}>
            <Text style={styles.noticeTitle}>※ 추천 안내</Text>
            <Text style={styles.noticeText}>
              {customer.name}님의 보장 분석 결과(부족 영역 + 위험도)와 메가라이프 5월 상품전략을 결합해
              선별한 추천 상품입니다. 정확한 보험료·인수 조건은 가입설계서 발행 시점의 약관에 따릅니다.
            </Text>
          </View>

          <View break />
          <View style={styles.sectionLabel}>
            <View style={styles.sectionLabelBar} />
            <Text style={styles.sectionLabelText}>맞춤 추천 — 보장 갭 매칭</Text>
            <Text style={styles.sectionLabelHint}>부족한 영역 우선</Text>
          </View>

          {matched.length > 0 ? (
            matched.map((p) => <ProductCard key={p.id} product={p} />)
          ) : (
            <View style={styles.empty}>
              <Text style={styles.emptyText}>매칭되는 보장 갭이 없습니다 — 현재 보장이 충분합니다.</Text>
            </View>
          )}
        </View>
      </Page>
    </>
  );
}

// ──────────── 부족 보장 표 ────────────

const shortageStyles = StyleSheet.create({
  wrap: { marginBottom: 20 },
  blockLabel: { flexDirection: 'row', alignItems: 'center', marginBottom: 10 },
  blockLabelBar: { width: 3, height: 14, backgroundColor: COLORS.primary, marginRight: 8 },
  blockLabelText: { fontSize: 13, fontWeight: FONT.weight.bold, color: COLORS.text },
  blockLabelHint: { marginLeft: 'auto', fontSize: 8.5, color: COLORS.textMuted },
  th: {
    backgroundColor: '#5B6B8C', color: '#FFFFFF',
    paddingVertical: 8, paddingHorizontal: 10,
    fontSize: 10, fontWeight: FONT.weight.semibold,
  },
  tr: {
    flexDirection: 'row', alignItems: 'center',
    paddingVertical: 9, paddingHorizontal: 10,
    borderBottomWidth: 0.5, borderBottomColor: COLORS.border,
  },
  cell: { fontSize: 10, color: COLORS.text },
  cellMuted: { fontSize: 10, color: COLORS.textSecondary },
  cellRed: { fontSize: 10.5, color: '#D8345F', fontWeight: FONT.weight.bold },
  pill: {
    backgroundColor: '#FDEAF0', color: '#D8345F',
    fontSize: 9, fontWeight: FONT.weight.bold,
    paddingHorizontal: 8, paddingVertical: 2,
    borderRadius: 10,
  },
  empty: {
    paddingVertical: 16, paddingHorizontal: 10,
    fontSize: 11, color: COLORS.textMuted, textAlign: 'center',
  },
});

interface ShortageRow {
  name: string;
  recommendedMan: number;  // 만원
  joinedMan: number;       // 만원
  shortageMan: number;     // 만원
}

function ShortageTable({ report }: { report: InsuranceReport }) {
  const recommendations = computeRecommendations(report);
  const joined = computeJoinedAmounts(report.insurance.contracts, report.customer.name);

  const rows: ShortageRow[] = [];
  for (const row of COVERAGE_MATRIX) {
    const key = matrixKey(row);
    const rec = recommendations.get(key);
    if (!rec) continue;
    const recommendedMan = Math.round(rec.recommended);
    const joinedMan = Math.floor((joined.get(key) ?? 0) / 10000);
    const shortageMan = Math.max(0, recommendedMan - joinedMan);
    if (shortageMan <= 0) continue;
    rows.push({ name: row.name, recommendedMan, joinedMan, shortageMan });
  }
  rows.sort((a, b) => b.shortageMan - a.shortageMan);

  return (
    <View style={shortageStyles.wrap}>
      <View style={shortageStyles.blockLabel}>
        <View style={shortageStyles.blockLabelBar} />
        <Text style={shortageStyles.blockLabelText}>현재 부족한 보장</Text>
        <Text style={shortageStyles.blockLabelHint}>단위: 만원</Text>
      </View>

      <View style={{ flexDirection: 'row' }}>
        <Text style={[shortageStyles.th, { flex: 3 }]}>핵심 부족 보장</Text>
        <Text style={[shortageStyles.th, { flex: 1.4, textAlign: 'right' }]}>권장금액</Text>
        <Text style={[shortageStyles.th, { flex: 1.4, textAlign: 'right' }]}>가입금액</Text>
        <Text style={[shortageStyles.th, { flex: 1.4, textAlign: 'right' }]}>부족금액</Text>
        <Text style={[shortageStyles.th, { flex: 1.1, textAlign: 'center' }]}>상태</Text>
      </View>

      {rows.length === 0 ? (
        <Text style={shortageStyles.empty}>부족한 보장이 없습니다 — 현재 보장이 충분합니다.</Text>
      ) : (
        rows.map((r) => (
          <View key={r.name} style={shortageStyles.tr}>
            <Text style={[shortageStyles.cell, { flex: 3 }]}>{r.name}</Text>
            <Text style={[shortageStyles.cellMuted, { flex: 1.4, textAlign: 'right' }]}>
              {r.recommendedMan.toLocaleString('ko-KR')}
            </Text>
            <Text style={[shortageStyles.cellMuted, { flex: 1.4, textAlign: 'right' }]}>
              {r.joinedMan.toLocaleString('ko-KR')}
            </Text>
            <Text style={[shortageStyles.cellRed, { flex: 1.4, textAlign: 'right' }]}>
              {r.shortageMan.toLocaleString('ko-KR')}
            </Text>
            <View style={{ flex: 1.1, alignItems: 'center' }}>
              <Text style={shortageStyles.pill}>부족</Text>
            </View>
          </View>
        ))
      )}
    </View>
  );
}

// ──────────── 카드 컴포넌트 ────────────

function ProductCard({ product }: { product: MonthlyProduct }) {
  return (
    <View style={styles.card} wrap={false}>
      <View style={styles.cardHeader}>
        <View style={[styles.badge, product.isNew ? styles.badgeNew : {}]}>
          <Text style={styles.badgeText}>{product.isNew ? 'NEW' : product.badge}</Text>
        </View>
        <Text style={styles.productName}>{product.name}</Text>
        <Text style={styles.insurer}>{product.company}</Text>
      </View>
      <Text style={styles.highlight}>{product.highlight}</Text>
      {product.premiumExample && (
        <Text style={styles.premiumLine}>참고 보험료: {product.premiumExample}</Text>
      )}
      {product.features.slice(0, 3).map((f, i) => (
        <View key={i} style={styles.feature}>
          <View style={styles.featureBullet} />
          <Text style={styles.featureText}>{f}</Text>
        </View>
      ))}
    </View>
  );
}

function NewProductCard({ product }: { product: MonthlyProduct }) {
  return (
    <View style={styles.newCard}>
      <View style={styles.newCardHeader}>
        <View style={[styles.badge, styles.badgeNew]}>
          <Text style={styles.badgeText}>NEW</Text>
        </View>
        <Text style={styles.newCardCompany}>{product.company}</Text>
        {product.releaseDate && (
          <Text style={styles.newCardDate}>{formatReleaseDate(product.releaseDate)}</Text>
        )}
      </View>
      <Text style={styles.newCardName}>{product.name}</Text>
      <Text style={styles.newCardHighlight}>{product.highlight}</Text>
      {product.features.slice(0, 2).map((f, i) => (
        <View key={i} style={styles.newCardFeature}>
          <View style={styles.newCardBullet} />
          <Text style={styles.newCardFeatureText}>{f}</Text>
        </View>
      ))}
    </View>
  );
}

// ──────────── 갭 매칭 로직 ────────────

interface CategoryGap {
  category: ProductCategory;
  totalShortage: number; // 만원
}

function pickGapMatchedProducts(report: InsuranceReport): MonthlyProduct[] {
  const recommendations = computeRecommendations(report);
  const joined = computeJoinedAmounts(report.insurance.contracts, report.customer.name);

  const productGaps = new Map<ProductCategory, number>();
  for (const row of COVERAGE_MATRIX) {
    const key = matrixKey(row);
    const rec = recommendations.get(key);
    if (!rec) continue;
    const j = (joined.get(key) ?? 0) / 10000;
    const shortage = Math.max(0, Math.round(rec.recommended) - Math.floor(j));
    if (shortage <= 0) continue;
    const productCats = MATRIX_TO_PRODUCT_CATEGORY[row.category] ?? [];
    for (const pc of productCats) {
      productGaps.set(pc, (productGaps.get(pc) ?? 0) + shortage);
    }
  }

  const sortedCats: CategoryGap[] = [...productGaps.entries()]
    .map(([category, totalShortage]) => ({ category, totalShortage }))
    .sort((a, b) => b.totalShortage - a.totalShortage);

  const picked: MonthlyProduct[] = [];
  const seenIds = new Set<string>();
  for (const { category } of sortedCats) {
    if (picked.length >= 3) break;
    const candidates = MONTHLY_PRODUCTS.filter(
      (p) => p.categories.includes(category) && !seenIds.has(p.id),
    );
    if (candidates.length === 0) continue;
    const sorted = [...candidates].sort(
      (a, b) => (b.isNew ? 1 : 0) - (a.isNew ? 1 : 0),
    );
    const product = sorted[0];
    picked.push(product);
    seenIds.add(product.id);
  }

  // 갭 매칭 결과 부족 시 신상품으로 보충
  if (picked.length < 3) {
    for (const p of MONTHLY_PRODUCTS) {
      if (picked.length >= 3) break;
      if (seenIds.has(p.id)) continue;
      if (!p.isNew) continue;
      picked.push(p);
      seenIds.add(p.id);
    }
  }

  return picked;
}

function formatReleaseDate(date: string): string {
  if (/^\d{4}-\d{2}-\d{2}$/.test(date)) {
    const [, m, d] = date.split('-');
    return `${m}/${d} 출시`;
  }
  if (/^\d{4}-\d{2}$/.test(date)) {
    const [, m] = date.split('-');
    return `${parseInt(m, 10)}월 출시`;
  }
  return date;
}
