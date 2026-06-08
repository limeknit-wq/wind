package com.appdoggaebi.megaliferootback.fc.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * FC 고객 (테이블: FC_고객).
 *
 * 격리 키: 담당자코드 = JWT noEmp. 본인 데이터만 조회/수정 가능.
 *
 * 출처구분:
 * - '수동': PlannerCustomers 등록 모달로 직접 입력
 * - 'DB스토어': root-common-back의 dbstore에서 구매. DB상품일련번호/캠페인명 자동 채움
 *
 * 태그: 최대 3개. 4개 이상 받으면 앞 3개만 저장.
 * 메모: 단일 컬럼, 수정 시 덮어쓰기.
 *
 * 오늘추천연락: AI(접촉이력 기반) 추천 캐시.
 * - 오늘추천계산일자 != 오늘이면 재계산 필요
 * - 접촉이력 INSERT/UPDATE/DELETE 시 무효화 (계산일자 NULL)
 * - 응답 시 일정 테이블의 오늘 일정도 별도 조회해서 함께 노출 (저장 X)
 */
@Entity
@Table(name = "FC_고객")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcCustomer {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "담당자코드", nullable = false, length = 10)
    private String managerEmployeeCode;

    /** '수동' / 'DB스토어' */
    @Nationalized
    @Column(name = "출처구분", nullable = false, length = 10)
    private String sourceType;

    /** root-common-back의 db스토어상품.일련번호 참조 (cross-DB, FK 아님) */
    @Column(name = "DB상품일련번호")
    private Long dbStoreItemId;

    @Nationalized
    @Column(name = "캠페인명", length = 200)
    private String campaignName;

    @Nationalized
    @Column(name = "이름", nullable = false, length = 50)
    private String name;

    /** 010-XXXX-XXXX 정규화 */
    @Column(name = "휴대전화", nullable = false, length = 20)
    private String phone;

    @Column(name = "생년월일", nullable = false)
    private LocalDate birthDate;

    /** '남성'/'여성'/null(모름) */
    @Nationalized
    @Column(name = "성별", length = 4)
    private String gender;

    @Nationalized
    @Column(name = "직업", length = 50)
    private String occupation;

    @Column(name = "이메일", length = 100)
    private String email;

    /** '서울', '전라북도 익산' 등 (검색용) */
    @Nationalized
    @Column(name = "지역", length = 100)
    private String region;

    @Nationalized
    @Column(name = "기본주소", length = 300)
    private String addressMain;

    @Nationalized
    @Column(name = "상세주소", length = 200)
    private String addressDetail;

    /** root-common-back db유형.코드 (lowercase: 환급금db 등) */
    @Nationalized
    @Column(name = "DB유형코드", nullable = false, length = 50)
    private String dbTypeCode;

    /** '대기'/'진행'/'계약'/'취소' */
    @Nationalized
    @Column(name = "진행상태", nullable = false, length = 10)
    private String progressStatus;

    @Column(name = "상담예정일시")
    private LocalDateTime consultAt;

    @Nationalized
    @Column(name = "태그1", length = 50)
    private String tag1;

    @Nationalized
    @Column(name = "태그2", length = 50)
    private String tag2;

    @Nationalized
    @Column(name = "태그3", length = 50)
    private String tag3;

    @Nationalized
    @Column(name = "메모")
    private String memo;

    /** WGS84 위도 (-90 ~ 90). 주소 geocode 결과. 경로 최적화에 사용. */
    @Column(name = "위도", precision = 10, scale = 7)
    private java.math.BigDecimal latitude;

    /** WGS84 경도 (-180 ~ 180). */
    @Column(name = "경도", precision = 10, scale = 7)
    private java.math.BigDecimal longitude;

    /** AI 추천 캐시: '전화'/'문자'/'방문'/'-' */
    @Nationalized
    @Column(name = "오늘추천연락", length = 10)
    private String todayRecommendedContact;

    @Column(name = "오늘추천계산일자")
    private LocalDate todayRecommendedComputedDate;

    /** AI 추천: 오늘 무엇을 어떻게 할지 구체적 행동 가이드 (1~3문장). */
    @Nationalized
    @Column(name = "오늘의액션")
    private String todayAction;

    /** 즐겨찾기 T/F. 상세 페이지 ★ 버튼에서 토글. */
    @Column(name = "즐겨찾기", nullable = false, length = 1)
    private String favoriteYn;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    @Column(name = "삭제여부", nullable = false, length = 1)
    private String deletedYn;

    /** 사주풀이 등 분석용 (선택 입력). '양력' / '음력' / null. */
    @Nationalized
    @Column(name = "음력양력구분", length = 2)
    private String calendarType;

    /** 0~23. null 가능. */
    @Column(name = "태어난시")
    private Integer birthHour;

    /** 0~59. null 가능. */
    @Column(name = "태어난분")
    private Integer birthMinute;

    /**
     * 이동통신사 — 'SKT' / 'KT' / 'LG U+' / '알뜰폰' / null.
     * 보고서 출력에서 CODEF 본인인증 시 입력한 통신사 값을 보고서 생성 성공 시 upsert.
     * 다음 인증 시 고객 검색으로 폼 자동 채움.
     */
    @Nationalized
    @Column(name = "통신사", length = 10)
    private String mobileCarrier;

    /**
     * 크레딧포유(보험계약조회) ID — AES-256-GCM 암호화된 base64 문자열로 저장.
     * 보험계약 인증 성공(CF-00000) 시 저장, 검색 시 복호화해서 폼에 채움.
     */
    @Column(name = "크레딧포유ID_암호", length = 200)
    private String credit4uIdEnc;

    /**
     * 크레딧포유 비밀번호 — AES-256-GCM 암호화된 base64 문자열로 저장.
     * 외부 서비스 비밀번호이므로 평문 저장 금지.
     */
    @Column(name = "크레딧포유비번_암호", length = 200)
    private String credit4uPasswordEnc;

    /**
     * 크레딧포유 본인인증 방식 — 'SMS' / 'PASS' / null (평문 라벨).
     * CODEF 호출 직전 '0'(SMS)/'1'(PASS) 코드로 변환. 보험계약 인증 성공 시 저장.
     */
    @Nationalized
    @Column(name = "크레딧포유인증방식", length = 10)
    private String credit4uAuthMethod;

    /** 수동 등록 팩토리 (PlannerCustomers 등록 모달). */
    public static FcCustomer createManual(String managerEmployeeCode,
                                          String name, String phone, LocalDate birthDate,
                                          String gender, String occupation, String email,
                                          String region, String addressMain, String addressDetail,
                                          String dbTypeCode, String progressStatus,
                                          LocalDateTime consultAt,
                                          String tag1, String tag2, String tag3,
                                          String memo,
                                          String calendarType, Integer birthHour, Integer birthMinute) {
        FcCustomer c = new FcCustomer();
        c.managerEmployeeCode = managerEmployeeCode;
        c.sourceType = "수동";
        c.name = name;
        c.phone = phone;
        c.birthDate = birthDate;
        c.gender = gender;
        c.occupation = occupation;
        c.email = email;
        c.region = region;
        c.addressMain = addressMain;
        c.addressDetail = addressDetail;
        c.dbTypeCode = dbTypeCode;
        c.progressStatus = (progressStatus == null) ? "대기" : progressStatus;
        c.consultAt = consultAt;
        c.tag1 = tag1;
        c.tag2 = tag2;
        c.tag3 = tag3;
        c.memo = memo;
        c.calendarType = calendarType;
        c.birthHour = birthHour;
        c.birthMinute = birthMinute;
        LocalDateTime now = LocalDateTime.now();
        c.registeredAt = now;
        c.modifiedAt = now;
        c.deletedYn = "F";
        c.favoriteYn = "F";
        return c;
    }

    /** DB스토어 구매 → 자동 등록 팩토리. */
    public static FcCustomer createFromDbStore(String managerEmployeeCode,
                                               Long dbStoreItemId, String campaignName,
                                               String name, String phone, LocalDate birthDate,
                                               String gender, String region,
                                               String dbTypeCode) {
        FcCustomer c = new FcCustomer();
        c.managerEmployeeCode = managerEmployeeCode;
        c.sourceType = "DB스토어";
        c.dbStoreItemId = dbStoreItemId;
        c.campaignName = campaignName;
        c.name = name;
        c.phone = phone;
        c.birthDate = birthDate;
        c.gender = gender;
        c.region = region;
        c.dbTypeCode = dbTypeCode;
        c.progressStatus = "대기";
        LocalDateTime now = LocalDateTime.now();
        c.registeredAt = now;
        c.modifiedAt = now;
        c.deletedYn = "F";
        c.favoriteYn = "F";
        return c;
    }

    /** 기본정보 + 태그 + 메모 + 진행상태 수정 (모달에서 일괄 수정용). */
    public void updateBasic(String name, String phone, LocalDate birthDate,
                            String gender, String occupation, String email,
                            String region, String addressMain, String addressDetail,
                            String dbTypeCode, String progressStatus, LocalDateTime consultAt,
                            String tag1, String tag2, String tag3, String memo,
                            String calendarType, Integer birthHour, Integer birthMinute) {
        this.name = name;
        this.phone = phone;
        this.birthDate = birthDate;
        this.gender = gender;
        this.occupation = occupation;
        this.email = email;
        this.region = region;
        this.addressMain = addressMain;
        this.addressDetail = addressDetail;
        this.dbTypeCode = dbTypeCode;
        if (progressStatus != null && !progressStatus.isBlank()) {
            this.progressStatus = progressStatus;
        }
        this.consultAt = consultAt;
        this.tag1 = tag1;
        this.tag2 = tag2;
        this.tag3 = tag3;
        this.memo = memo;
        this.calendarType = calendarType;
        this.birthHour = birthHour;
        this.birthMinute = birthMinute;
        this.modifiedAt = LocalDateTime.now();
    }

    /**
     * 주소 geocode 결과 반영.
     * - 좌표 모두 있음 → lat/lng 저장 (기본주소/상세주소는 호출자가 미리 set한 값 유지)
     * - 좌표 null → 부정확한 주소로 간주: 기본주소·상세주소·위도·경도 모두 비움.
     *   (경로 최적화에 못 쓰는 주소는 저장 의미 없음 — 사용자가 웹 주소검색으로 재입력)
     */
    public void applyGeocode(java.math.BigDecimal latitude, java.math.BigDecimal longitude) {
        if (latitude != null && longitude != null) {
            this.latitude = latitude;
            this.longitude = longitude;
        } else {
            this.addressMain = null;
            this.addressDetail = null;
            this.latitude = null;
            this.longitude = null;
        }
        this.modifiedAt = LocalDateTime.now();
    }

    /** 진행상태 변경. */
    public void changeStatus(String progressStatus) {
        this.progressStatus = progressStatus;
        this.modifiedAt = LocalDateTime.now();
    }

    /** AI 추천 결과 저장. action은 구체적 행동 가이드. */
    public void applyTodayRecommendation(String recommendedContact, String action) {
        this.todayRecommendedContact = recommendedContact;
        this.todayAction = action;
        this.todayRecommendedComputedDate = LocalDate.now();
        this.modifiedAt = LocalDateTime.now();
    }

    /** 즐겨찾기 토글. */
    public void toggleFavorite() {
        this.favoriteYn = "T".equals(this.favoriteYn) ? "F" : "T";
        this.modifiedAt = LocalDateTime.now();
    }

    /** 즐겨찾기 명시 설정. */
    public void setFavorite(boolean on) {
        this.favoriteYn = on ? "T" : "F";
        this.modifiedAt = LocalDateTime.now();
    }

    public boolean isFavorite() {
        return "T".equals(this.favoriteYn);
    }

    /** 통신사 갱신 (보고서 출력에서 본인인증 시 사용한 통신사를 기억). */
    public void updateMobileCarrier(String mobileCarrier) {
        this.mobileCarrier = mobileCarrier;
        this.modifiedAt = LocalDateTime.now();
    }

    /**
     * 크레딧포유 ID/비번/인증방식 갱신.
     * @param credit4uIdEnc          AES 암호문 (base64)
     * @param credit4uPasswordEnc    AES 암호문 (base64)
     * @param credit4uAuthMethod     'SMS' / 'PASS' / null (평문 라벨)
     */
    public void updateCredit4uCredentials(String credit4uIdEnc, String credit4uPasswordEnc, String credit4uAuthMethod) {
        this.credit4uIdEnc = credit4uIdEnc;
        this.credit4uPasswordEnc = credit4uPasswordEnc;
        this.credit4uAuthMethod = credit4uAuthMethod;
        this.modifiedAt = LocalDateTime.now();
    }

    /** 접촉이력 변경 시 추천 캐시 무효화 (계산일자 NULL). */
    public void invalidateTodayRecommendation() {
        this.todayRecommendedComputedDate = null;
        this.modifiedAt = LocalDateTime.now();
    }

    public void markDeleted() {
        this.deletedYn = "T";
        this.modifiedAt = LocalDateTime.now();
    }
}
