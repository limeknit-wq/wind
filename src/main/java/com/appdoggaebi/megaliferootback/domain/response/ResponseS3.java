package com.appdoggaebi.megaliferootback.domain.response;

import lombok.Data;

@Data
public class ResponseS3 {
    private boolean result;
    private String message;
    private String presignedUrl;
    private String fileUrl;
}
