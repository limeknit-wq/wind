package com.appdoggaebi.megaliferootback.fc.maps.route.controller;

import com.appdoggaebi.megaliferootback.fc.auth.CurrentEmployeeCode;
import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.maps.route.dto.RouteOptimizeRequest;
import com.appdoggaebi.megaliferootback.fc.maps.route.service.RouteOptimizeService;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/planner/route")
public class RouteOptimizeController {

    private final RouteOptimizeService service;

    public RouteOptimizeController(RouteOptimizeService service) {
        this.service = service;
    }

    @PostMapping("/optimize")
    public Map<String, Object> optimize(@CurrentEmployeeCode String employeeCode,
                                        @RequestBody RouteOptimizeRequest req) {
        return FcApiResponse.ok(service.optimize(req));
    }
}
