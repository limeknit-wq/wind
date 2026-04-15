package com.appdoggaebi.megaliferootback.controller;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyPOPUP;
import com.appdoggaebi.megaliferootback.system.domain.response.*;
import com.appdoggaebi.megaliferootback.system.service.PopupService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/system")
@Slf4j
public class SystemController {

    private final PopupService popupService;

    @GetMapping("/popups")
    public ResponsePopupPage getPopups() {
        return popupService.findAllResponse();
    }

    @GetMapping("/popups/active")
    public ResponsePopupPage getActivePopups() {
        return popupService.findActivePopupsResponse();
    }

    @PostMapping("/popups")
    public ResponsePopup createPopup(@RequestBody SyPOPUP popup) {
        return popupService.createPopupResponse(popup);
    }

    @PutMapping("/popups/{id}")
    public ResponsePopup updatePopup(@PathVariable Long id, @RequestBody SyPOPUP popup) {
        return popupService.updatePopupResponse(id, popup);
    }

    @DeleteMapping("/popups/{id}")
    public ResponsePopup deletePopup(@PathVariable Long id) {
        return popupService.deletePopupResponse(id);
    }
}
