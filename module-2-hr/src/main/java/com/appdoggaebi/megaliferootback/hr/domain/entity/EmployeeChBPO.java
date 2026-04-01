package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_첨부파일")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeChBPO.Id.class)
public class EmployeeChBPO {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "첨부서류명", length = 100)
    private String DocumentName;

    @Column(name = "파일명", length = 100)
    private String fileName;

    @Column(name = "바이너리파일", columnDefinition = "varbinary(max)")
    private byte[] colUnnamed;

    @Column(name = "파일사이즈")
    private Long colUnnamed2;

    @Column(name = "파일경로", length = 200)
    private String filePath;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String employeeCode;
        private Long serialNumber;
    }
}