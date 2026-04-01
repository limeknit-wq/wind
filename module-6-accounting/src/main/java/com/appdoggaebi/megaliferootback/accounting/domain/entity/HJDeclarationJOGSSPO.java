package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "확정신고_종이계산서파일")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class HJDeclarationJOGSSPO {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "확정년월", length = 6)
    private String colUnnamed;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "파일명", length = 100)
    private String fileName;

    @Column(name = "파일경로", length = 300)
    private String filePath;

    @Column(name = "비고", length = 300)
    private String remarks;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}