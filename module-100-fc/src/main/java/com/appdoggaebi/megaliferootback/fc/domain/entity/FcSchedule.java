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
import java.time.LocalTime;

/**
 * FC 일정 (테이블: FC_일정).
 *
 * 격리 키: FC사원코드 = JWT noEmp. 다른 FC 데이터 접근 시 404.
 *
 * 정책:
 * - 일정유형: '개인 일정' / '고객 미팅' / '교육' / '내부 일정' (한글 고정 4종)
 * - 고객 연결: '고객 미팅'일 때만 customerId 채움. 다른 유형은 항상 null
 * - 종일여부 'T'면 시작/종료 시간 null
 * - 단일 날짜 (멀티데이 미지원), 반복 미지원, 알림 미지원
 */
@Entity
@Table(name = "FC_일정")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcSchedule {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "FC사원코드", nullable = false, length = 10)
    private String fcEmployeeCode;

    @Nationalized
    @Column(name = "제목", nullable = false, length = 200)
    private String title;

    @Nationalized
    @Column(name = "일정유형", nullable = false, length = 20)
    private String scheduleType;

    /** '고객 미팅'일 때만 채움. cross-module, FK 제약 없음. */
    @Column(name = "고객일련번호")
    private Long customerId;

    @Column(name = "일정날짜", nullable = false)
    private LocalDate scheduleDate;

    /** 종일이면 null. */
    @Column(name = "시작시간")
    private LocalTime startTime;

    @Column(name = "종료시간")
    private LocalTime endTime;

    @Column(name = "종일여부", nullable = false, length = 1)
    private String allDayYn;

    @Nationalized
    @Column(name = "메모")
    private String memo;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    @Column(name = "삭제여부", nullable = false, length = 1)
    private String deletedYn;

    public static FcSchedule create(String fcEmployeeCode, String title, String scheduleType,
                                    Long customerId, LocalDate scheduleDate,
                                    LocalTime startTime, LocalTime endTime,
                                    boolean allDay, String memo) {
        FcSchedule s = new FcSchedule();
        s.fcEmployeeCode = fcEmployeeCode;
        s.title = title;
        s.scheduleType = scheduleType;
        // 고객 미팅 외에는 customerId 강제 null
        s.customerId = "고객 미팅".equals(scheduleType) ? customerId : null;
        s.scheduleDate = scheduleDate;
        s.allDayYn = allDay ? "T" : "F";
        // 종일이면 시간 강제 null
        s.startTime = allDay ? null : startTime;
        s.endTime = allDay ? null : endTime;
        s.memo = memo;
        LocalDateTime now = LocalDateTime.now();
        s.registeredAt = now;
        s.modifiedAt = now;
        s.deletedYn = "F";
        return s;
    }

    public void updateBasic(String title, String scheduleType, Long customerId,
                            LocalDate scheduleDate, LocalTime startTime, LocalTime endTime,
                            boolean allDay, String memo) {
        this.title = title;
        this.scheduleType = scheduleType;
        this.customerId = "고객 미팅".equals(scheduleType) ? customerId : null;
        this.scheduleDate = scheduleDate;
        this.allDayYn = allDay ? "T" : "F";
        this.startTime = allDay ? null : startTime;
        this.endTime = allDay ? null : endTime;
        this.memo = memo;
        this.modifiedAt = LocalDateTime.now();
    }

    public void markDeleted() {
        this.deletedYn = "T";
        this.modifiedAt = LocalDateTime.now();
    }

    public boolean isAllDay() {
        return "T".equals(this.allDayYn);
    }

    public boolean isOwnedBy(String employeeCode) {
        return this.fcEmployeeCode != null && this.fcEmployeeCode.equals(employeeCode);
    }
}
