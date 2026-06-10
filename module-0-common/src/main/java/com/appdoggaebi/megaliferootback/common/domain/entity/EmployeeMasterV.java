package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.Immutable;

/**
 * 사원마스터V (DB VIEW) — 읽기 전용 엔티티
 * <p>
 * 사원마스터 INNER JOIN 사원점포변경이력_시점별V 로 구성된 뷰.
 * 현재 시점(getdate()) 기준 사원의 조직계층 + 인적정보를 제공한다.
 * <p>
 * 용도:
 * - 수수료규정등록(MCB) 지급규정등록 탭: 사업단 LIKE 필터, 조직계층/사원명/직책/재직구분 enrichment
 * - 수수료규정등록(MCB) 규정조회 탭: 사업단 = 필터, 직책코드 필터
 */
@Entity
@Immutable
@Table(name = "사원마스터V")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class EmployeeMasterV {

    @Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "사업단", length = 10)
    private String businessUnit;

    @Column(name = "사업단명", length = 50)
    private String businessUnitName;

    @Column(name = "본부", length = 10)
    private String headquarters;

    @Column(name = "본부명", length = 50)
    private String headquartersName;

    @Column(name = "지점", length = 10)
    private String subBranch;

    @Column(name = "지점명", length = 50)
    private String subBranchName;

    @Column(name = "센터", length = 10)
    private String center;

    @Column(name = "센터명", length = 50)
    private String centerName;

    @Column(name = "팀", length = 10)
    private String team;

    @Column(name = "팀명", length = 50)
    private String teamName;

    @Column(name = "사원명", length = 40)
    private String employeeName;

    @Column(name = "직책", length = 50)
    private String positionName;

    @Column(name = "직책코드", length = 10)
    private String positionCode;

    @Column(name = "재직여부", length = 10)
    private String resignedYn;
}
