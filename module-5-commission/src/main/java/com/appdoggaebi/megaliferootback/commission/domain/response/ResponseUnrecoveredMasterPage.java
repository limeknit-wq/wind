package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto2_UnrecoveredMaster;
import lombok.Data;

import java.util.List;

@Data
public class ResponseUnrecoveredMasterPage {
    private String message;
    private boolean result;
    private List<Dto2_UnrecoveredMaster> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
    /** 전체 개별 row (프론트에서 사원 클릭 시 필터링용) */
    private List<Dto2_UnrecoveredMaster> details;
}
