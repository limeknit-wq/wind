package com.appdoggaebi.megaliferootback.system.controller;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyPOPUP;
import com.appdoggaebi.megaliferootback.system.domain.request.RequestPopup;
import com.appdoggaebi.megaliferootback.system.domain.response.ResponsePopup;
import com.appdoggaebi.megaliferootback.system.domain.response.ResponsePopupPage;
import com.appdoggaebi.megaliferootback.system.service.PopupService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/system/popups")
@Slf4j
public class PopupController {

    private final PopupService popupService;

    /**
     * 팝업 목록 조회
     */
    @GetMapping
    public ResponsePopupPage getPopups() {
        return popupService.findAllResponse();
    }

    /**
     * 사용중인 팝업 목록 조회
     */
    @GetMapping("/active")
    public ResponsePopupPage getActivePopups() {
        return popupService.findActivePopupsResponse();
    }

    /**
     * 팝업 등록
     */
    @PostMapping
    public ResponsePopup createPopup(@RequestBody SyPOPUP popup) {
        return popupService.createPopupResponse(popup);
    }

    /**
     * 팝업 수정
     */
    @PutMapping("/{id}")
    public ResponsePopup updatePopup(@PathVariable Long id, @RequestBody SyPOPUP popup) {
        return popupService.updatePopupResponse(id, popup);
    }

    /**
     * 팝업 삭제
     */
    @DeleteMapping("/{id}")
    public ResponsePopup deletePopup(@PathVariable Long id) {
        return popupService.deletePopupResponse(id);
    }
}
