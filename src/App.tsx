// 테스트 주석 - push 확인용
import { useState, useRef, useEffect } from 'react';
import { BrowserRouter, Routes, Route, Navigate, useParams, useLocation } from 'react-router-dom';
import { ThemeProvider } from './contexts/ThemeContext';
import { AuthProvider, useAuth } from './contexts/AuthContext';
import MainLayout from './components/layout/MainLayout';
import AdminPortalLayout from './components/layout/AdminPortalLayout';
import PlannerLayout from './components/layout/PlannerLayout';
import SubscriptionGate from './components/fc/SubscriptionGate';
import LoginPage from './pages/user/LoginPage';
import FindAccountPage from './pages/user/FindAccountPage';
import SignUpPage from './pages/user/SignUpPage';
import RoleSelectPage from './pages/user/RoleSelectPage';
import PlannerDashboard from './pages/fc/PlannerDashboard';
import PlannerTodaySales from './pages/fc/PlannerTodaySales';
import PlannerDbStore from './pages/fc/PlannerDbStore';
import PlannerDbProductDetail, { PRODUCT_DETAILS } from './pages/fc/PlannerDbProductDetail';
import PlannerPlaceholder from './pages/fc/PlannerPlaceholder';
import PlannerConvenienceInsurerSites from './pages/fc/PlannerConvenienceInsurerSites';
import PlannerConvenienceCalculators from './pages/fc/PlannerConvenienceCalculators';
import PlannerConvenienceSaju from './pages/fc/PlannerConvenienceSaju';
import PlannerSchedule from './pages/fc/PlannerSchedule';
import PlannerClaim from './pages/fc/PlannerClaim';
import PlannerClaimInsurerNumbers from './pages/fc/PlannerClaimInsurerNumbers';
import PlannerClaimRequest from './pages/fc/PlannerClaimRequest';
import PlannerReport from './pages/fc/PlannerReport';
import PlannerNotice from './pages/fc/PlannerNotice';
import PlannerNews from './pages/fc/PlannerNews';
import PlannerPremiumCompare from './pages/fc/PlannerPremiumCompare';
import PlannerCustomers from './pages/fc/PlannerCustomers';
import PlannerCustomerDetail from './pages/fc/PlannerCustomerDetail';
import PlannerEducation from './pages/fc/PlannerEducation';
import PlannerEducationMyClassroom from './pages/fc/PlannerEducationMyClassroom';
import PlannerEducationLayout from './components/layout/PlannerEducationLayout';
import PlannerDesignRequest from './pages/fc/PlannerDesignRequest';
import PlannerSettings from './pages/fc/PlannerSettings';
import PlannerSubscription from './pages/fc/PlannerSubscription';
import PlannerSubscriptionUpgrade from './pages/fc/PlannerSubscriptionUpgrade';
import PlannerNoticeDetail from './pages/fc/PlannerNoticeDetail';
import PlannerNoticeWrite from './pages/fc/PlannerNoticeWrite';
import PlannerInquiry from './pages/fc/PlannerInquiry';
import PlannerInquiryDetail from './pages/fc/PlannerInquiryDetail';
import PlannerEduDetail from './pages/fc/PlannerEduDetail';
import PlannerEduPlayer from './pages/fc/PlannerEduPlayer';
import PlannerCart from './pages/fc/PlannerCart';
import PlannerPointCharge from './pages/fc/PlannerPointCharge';
import PlannerPointHistory from './pages/fc/PlannerPointHistory';
import PlannerPaymentComplete from './pages/fc/PlannerPaymentComplete';
import PlannerPaymentSuccess from './pages/fc/PlannerPaymentSuccess';
import PlannerPaymentFail from './pages/fc/PlannerPaymentFail';
import PlannerInsuranceAnalysis from './pages/fc/PlannerInsuranceAnalysis';
import PlannerInsuranceDesign from './pages/fc/PlannerInsuranceDesign';
import PlannerInsuranceReport from './pages/fc/PlannerInsuranceReport';
import PlannerDevTest from './pages/fc/PlannerDevTest';
import PlannerDevTestJongwan from './pages/fc/PlannerDevTestJongwan';
import PlannerDevTestConsultation from './pages/fc/PlannerDevTestConsultation';
import PlannerDevTestEmployee from './pages/fc/PlannerDevTestEmployee';
import PlannerCustomerSurvey from './pages/fc/PlannerCustomerSurvey';

function PlannerDbProductDetailRoute() {
  const { slug } = useParams();
  const data = slug ? PRODUCT_DETAILS[slug] : undefined;
  if (!data) return <Navigate to="/planner/db-store" replace />;
  return <PlannerDbProductDetail data={data} />;
}

function PlannerRoutes() {
  return (
    <Routes>
      <Route element={<PlannerLayout />}>
        <Route path="/planner/dashboard" element={<PlannerDashboard />} />
        <Route path="/planner/today-sales" element={<PlannerTodaySales />} />
        <Route path="/planner/notice" element={<PlannerNotice />} />
        <Route path="/planner/news" element={<PlannerNews />} />
        <Route path="/planner/claim/premium-compare" element={<SubscriptionGate><PlannerPremiumCompare /></SubscriptionGate>} />
        <Route path="/planner/notice/write" element={<PlannerNoticeWrite />} />
        <Route path="/planner/notice/:id" element={<PlannerNoticeDetail />} />
        <Route path="/planner/inquiry" element={<PlannerInquiry />} />
        <Route path="/planner/inquiry/:id" element={<PlannerInquiryDetail />} />
        <Route path="/planner/customers" element={<PlannerCustomers />} />
        <Route path="/planner/customers/:id" element={<PlannerCustomerDetail />} />
        <Route path="/planner/db-store" element={<PlannerDbStore />} />
        <Route path="/planner/db-store/product/:slug" element={<PlannerDbProductDetailRoute />} />
        <Route path="/planner/db-store/products" element={<PlannerPlaceholder title="상품 관리" />} />
        <Route path="/planner/db-store/orders" element={<PlannerPlaceholder title="주문 관리" />} />
        <Route path="/planner/db-store/points" element={<PlannerPlaceholder title="포인트 관리" />} />
        <Route path="/planner/schedule" element={<PlannerSchedule />} />
        <Route path="/planner/education" element={<PlannerEducationLayout />}>
          <Route index element={<PlannerEducation />} />
          <Route path="my-classroom" element={<PlannerEducationMyClassroom />} />
          <Route path=":id" element={<PlannerEduDetail />} />
          <Route path=":id/play" element={<PlannerEduPlayer />} />
        </Route>
        <Route path="/planner/design-request" element={<PlannerDesignRequest />} />
        <Route path="/planner/claim" element={<SubscriptionGate><PlannerClaim /></SubscriptionGate>} />
        <Route path="/planner/claim/ai-analysis" element={<SubscriptionGate><PlannerInsuranceAnalysis /></SubscriptionGate>} />
        <Route path="/planner/claim/ai-analysis/design" element={<SubscriptionGate><PlannerInsuranceDesign /></SubscriptionGate>} />
        <Route path="/planner/claim/ai-analysis/report" element={<SubscriptionGate><PlannerInsuranceReport /></SubscriptionGate>} />
        <Route path="/planner/claim/request" element={<SubscriptionGate><PlannerClaimRequest /></SubscriptionGate>} />
        <Route path="/planner/claim/insurer-numbers" element={<SubscriptionGate><PlannerClaimInsurerNumbers /></SubscriptionGate>} />
        {/* 편의 기능 (UI 플레이스홀더 — 기능 미구현) */}
        <Route path="/planner/convenience" element={<Navigate to="/planner/convenience/saju" replace />} />
        <Route path="/planner/convenience/saju" element={<PlannerConvenienceSaju />} />
        <Route path="/planner/convenience/treatment-claim" element={<PlannerPlaceholder title="진료내역 청구분석" />} />
        <Route path="/planner/convenience/root-talk" element={<PlannerPlaceholder title="ROOT Talk" />} />
        <Route path="/planner/convenience/calculators" element={<PlannerConvenienceCalculators />} />
        <Route path="/planner/convenience/insurer-sites" element={<PlannerConvenienceInsurerSites />} />
        <Route path="/planner/report" element={<SubscriptionGate><PlannerReport /></SubscriptionGate>} />
        <Route path="/planner/dev-test" element={<PlannerDevTest />} />
        <Route path="/planner/dev-test/jongwan" element={<PlannerDevTestJongwan />} />
        <Route path="/planner/dev-test/consultation" element={<PlannerDevTestConsultation />} />
        <Route path="/planner/dev-test/employee" element={<PlannerDevTestEmployee />} />
        <Route path="/planner/cart" element={<PlannerCart />} />
        <Route path="/planner/point-charge" element={<PlannerPointCharge />} />
        <Route path="/planner/point-history" element={<PlannerPointHistory />} />
        <Route path="/planner/payment-complete" element={<PlannerPaymentComplete />} />
        <Route path="/planner/payment-success" element={<PlannerPaymentSuccess />} />
        <Route path="/planner/payment-fail" element={<PlannerPaymentFail />} />
        <Route path="/planner/insurance-analysis" element={<Navigate to="/planner/claim/ai-analysis" replace />} />
        <Route path="/planner/subscription" element={<PlannerSubscription />} />
        <Route path="/planner/subscription/upgrade" element={<PlannerSubscriptionUpgrade />} />
        <Route path="/planner/settings" element={<PlannerSettings />} />
        <Route path="*" element={<Navigate to="/planner/dashboard" replace />} />
      </Route>
    </Routes>
  );
}

function AuthenticatedRoutes() {
  return (
    <Routes>
      <Route element={<AdminPortalLayout />}>
        <Route path="/" element={<Navigate to="/admin/dashboard" replace />} />
        {/* KeepAliveOutlet handles rendering — wildcard catches all paths */}
        <Route path="*" element={null} />
      </Route>
    </Routes>
  );
}

export default function App() {
  return (
    <ThemeProvider>
      <AuthProvider>
        <BrowserRouter>
          <AppRouter />
        </BrowserRouter>
      </AuthProvider>
    </ThemeProvider>
  );
}

function SplashVideo({ onEnd }: { onEnd: () => void }) {
  return (
    <div className="splash-video-overlay">
      <video autoPlay muted playsInline onEnded={onEnd} className="splash-video">
        <source src="/root_splash.mp4" type="video/mp4" />
      </video>
    </div>
  );
}

function AppRouter() {
  const location = useLocation();
  const { isLoggedIn, user } = useAuth();
  const [splashType, setSplashType] = useState<'video' | null>(null);
  const [roleSelected, setRoleSelected] = useState<boolean>(
    () => localStorage.getItem('selectedRole') !== null
  );

  // 공개 AI 사전 설문지 — 인증·역할 선택 무관. 알림톡 진입 전용 라우트.
  if (location.pathname.startsWith('/survey/')) {
    return (
      <Routes>
        <Route path="/survey/:token" element={<PlannerCustomerSurvey />} />
      </Routes>
    );
  }

  // FC 권한(FC_USER / FC_ADMIN)은 RoleSelect 건너뛰고 자동으로 planner 진입.
  // PlannerTopBar 의 "화면 선택으로" 버튼은 sessionStorage.skipFcAutoEntry='1' set + reload.
  // 이 플래그가 있으면 mount 시 1회 skip 후 즉시 지움 (다음 새로고침/세션부터는 다시 자동 진입).
  const fcAutoEnteredRef = useRef(sessionStorage.getItem('skipFcAutoEntry') === '1');
  useEffect(() => {
    if (sessionStorage.getItem('skipFcAutoEntry') === '1') {
      sessionStorage.removeItem('skipFcAutoEntry');
      return;
    }
    if (isLoggedIn && !roleSelected && !fcAutoEnteredRef.current
        && typeof user?.authority === 'string' && user.authority.startsWith('FC_')) {
      fcAutoEnteredRef.current = true;
      localStorage.setItem('selectedRole', 'planner');
      setRoleSelected(true);
    }
  }, [isLoggedIn, roleSelected, user]);
  // 최초 마운트는 "복원된 세션"일 수 있으므로 새 로그인 전이로 오인하지 않도록 null 센티넬 사용.
  // 새로고침/redirect 시 isLoggedIn=true 인 채로 시작 → 역할 선택 초기화/스플래시 발동되면 안 됨.
  const prevLoggedIn = useRef<boolean | null>(null);

  useEffect(() => {
    if (prevLoggedIn.current === null) {
      prevLoggedIn.current = isLoggedIn;
      return;
    }
    if (isLoggedIn && !prevLoggedIn.current) {
      const type = localStorage.getItem('splashType') as 'video' | null;
      localStorage.removeItem('splashType');
      setSplashType(type);
      // 새 로그인이면 역할 선택 초기화 + FC 자동진입 플래그도 리셋 (다시 한 번 자동 진입 허용)
      localStorage.removeItem('selectedRole');
      setRoleSelected(false);
      fcAutoEnteredRef.current = false;
    }
    prevLoggedIn.current = isLoggedIn;
  }, [isLoggedIn]);

  if (!isLoggedIn) {
    return (
      <Routes>
        <Route path="/find-account" element={<FindAccountPage />} />
        <Route path="/sign-up" element={<SignUpPage />} />
        <Route path="*" element={<LoginPage />} />
      </Routes>
    );
  }

  if (splashType === 'video') {
    return <SplashVideo onEnd={() => setSplashType(null)} />;
  }

  if (!roleSelected) {
    return (
      <RoleSelectPage
        onSelect={(role) => {
          localStorage.setItem('selectedRole', role);
          setRoleSelected(true);
        }}
      />
    );
  }

  const selectedRole = localStorage.getItem('selectedRole');
  if (selectedRole === 'planner') {
    return <PlannerRoutes />;
  }

  return <AuthenticatedRoutes />;
}
