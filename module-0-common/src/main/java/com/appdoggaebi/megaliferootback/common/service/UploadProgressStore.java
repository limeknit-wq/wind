package com.appdoggaebi.megaliferootback.common.service;

import org.springframework.stereotype.Component;

import java.util.concurrent.ConcurrentHashMap;

/**
 * 업로드 진행률 공유 저장소.
 * 대량 업로드 시 프론트에서 폴링하여 진행 상황을 표시할 수 있도록 한다.
 *
 * 사용법:
 * 1. 업로드 시작 전: start(uploadId, totalRows)
 * 2. 배치 처리 중:   update(uploadId, currentCount)
 * 3. 업로드 완료 후: remove(uploadId)
 * 4. 프론트 폴링:    get(uploadId) → int[]{current, total} or null
 */
@Component
public class UploadProgressStore {

    private final ConcurrentHashMap<String, int[]> map = new ConcurrentHashMap<>();

    public void start(String uploadId, int total) {
        map.put(uploadId, new int[]{0, total});
    }

    public void update(String uploadId, int current) {
        int[] arr = map.get(uploadId);
        if (arr != null) {
            arr[0] = current;
        }
    }

    public int[] get(String uploadId) {
        return map.get(uploadId);
    }

    public void remove(String uploadId) {
        map.remove(uploadId);
    }
}
