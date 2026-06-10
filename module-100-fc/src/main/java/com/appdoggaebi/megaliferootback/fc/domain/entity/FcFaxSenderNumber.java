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

import java.time.LocalDateTime;

/**
 * FC 팩스 발신번호 — 본인 팝빌 등록 발신번호 풀.
 *
 * <p>격리키: 담당자코드 = JWT noEmp. 본인 등록 번호만 본인 드롭다운에 노출.
 * 등록 절차: 팝빌 포털에서 본인 인증으로 발신번호 등록 → 우리 백엔드가 `checkSenderNumber()` 로 확인 → 본 row INSERT.
 *
 * <p>발신번호는 메가라이프 사업자번호(corpNum) 풀에 공유되지만, 본 테이블의 격리로
 * 각 FC 가 본인이 등록한 번호만 사용하도록 강제한다.
 */
@Entity
@Table(name = "FC_팩스_발신번호")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcFaxSenderNumber {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "담당자코드", nullable = false, length = 10)
    private String managerEmployeeCode;

    /** 발신팩스번호 — 숫자만 저장 (10자리 또는 11자리, 하이픈 X) */
    @Column(name = "발신번호", nullable = false, length = 20)
    private String senderNumber;

    /** 별칭 — 사용자 식별용 ("내 휴대폰" / "사무실 팩스" 등). 선택 입력 */
    @Nationalized
    @Column(name = "별칭", length = 50)
    private String alias;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "삭제여부", nullable = false, length = 1)
    private String deletedYn;

    public static FcFaxSenderNumber create(String managerEmployeeCode, String senderNumber, String alias) {
        FcFaxSenderNumber e = new FcFaxSenderNumber();
        e.managerEmployeeCode = managerEmployeeCode;
        e.senderNumber = senderNumber;
        e.alias = alias;
        e.registeredAt = LocalDateTime.now();
        e.deletedYn = "F";
        return e;
    }

    public void markDeleted() {
        this.deletedYn = "T";
    }
}
