package com.appdoggaebi.megaliferootback.controller;

import com.appdoggaebi.megaliferootback.domain.request.RequestS3;
import com.appdoggaebi.megaliferootback.domain.response.ResponseS3;
import com.appdoggaebi.megaliferootback.service.ServiceS3;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequiredArgsConstructor
@RequestMapping(value = "v1/s3")
@Slf4j
public class ControllerS3 {

    private final ServiceS3 serviceS3;

    @PostMapping("/presigned-url")
    public ResponseS3 getPresignedUrl(@RequestBody RequestS3 request) {
        return serviceS3.generatePresignedUrl(request);
    }
}
