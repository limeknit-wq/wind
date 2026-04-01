package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "SY_본부스텝정보")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyHeadquartersSTInfo {

    @Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "소속", length = 50)
    private String colUnnamed;

    @Column(name = "성명", length = 50)
    private String Name;

    @Column(name = "직책", length = 50)
    private String colUnnamed2;

    @Column(name = "전화번호", length = 50)
    private String phoneNumber;

    @Column(name = "내선", length = 50)
    private String colUnnamed3;

    @Column(name = "휴대전화", length = 50)
    private String Telephone;

    @Column(name = "색상", length = 50)
    private String colUnnamed4;

    @Column(name = "비고", length = 300)
    private String remarks;

    @Column(name = "순서")
    private Integer sortOrder;

}