package com.appdoggaebi.megaliferootback.system.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.system.repository.SyBusinessDBBManagementRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/system/generic")
@Slf4j
public class SystemGenericController {

    private final SyBusinessDBBManagementRepository buPasswordRepository;

    @GetMapping("/bu-password")
    public GenericPageResponse getBuPassword(
            @RequestParam(required = false) String storeCode) {
        if (storeCode != null && !storeCode.isEmpty()) {
            var list = buPasswordRepository.findByAffiliatedBusinessUnit(storeCode);
            return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
        }
        var list = buPasswordRepository.findAll();
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }
}
