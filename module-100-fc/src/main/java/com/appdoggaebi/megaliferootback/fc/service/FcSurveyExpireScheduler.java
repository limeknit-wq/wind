package com.appdoggaebi.megaliferootback.fc.service;

import lombok.RequiredArgsConstructor;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * 만료된 사전 설문지(상태='S' + 만료시각 < now) 일괄 'E' 처리.
 * 매일 KST 01:00 (UTC 16:00). EC2 OS=UTC, JVM=Asia/Seoul 강제 — cron 은 KST 기준.
 */
@Component
@RequiredArgsConstructor
public class FcSurveyExpireScheduler {

    private final FcSurveyService surveyService;

    @Scheduled(cron = "0 0 1 * * *", zone = "Asia/Seoul")
    public void run() {
        surveyService.expireOverdue();
    }
}
