package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import lombok.Data;

@Data
public class Dto2_FpAccount {
    private String headquartersName; // 본부명
    private String branchName;       // 지사명
    private String subBranchName;    // 지점명
    private String noEmp;            // 사번
    private String employeeName;     // 사원명
    private String workStatus;       // 근무상태 (재직여부)
    private String accountnum;       // 계좌번호
    private String banknm;           // 은행
    private String depositor;        // 예금주
    private String acctargetyn;      // 정산대상
    private String divtargetyn;      // 분급대상
    private String standardyn;       // 표준활동
}
