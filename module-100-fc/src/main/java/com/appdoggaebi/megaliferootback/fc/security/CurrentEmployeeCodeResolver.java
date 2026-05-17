package com.appdoggaebi.megaliferootback.fc.security;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.core.MethodParameter;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.bind.support.WebDataBinderFactory;
import org.springframework.web.context.request.NativeWebRequest;
import org.springframework.web.method.support.HandlerMethodArgumentResolver;
import org.springframework.web.method.support.ModelAndViewContainer;
import org.springframework.web.server.ResponseStatusException;

@Component
public class CurrentEmployeeCodeResolver implements HandlerMethodArgumentResolver {

    private static final String BEARER = "Bearer ";

    private final FcJwtParser jwtParser;

    public CurrentEmployeeCodeResolver(FcJwtParser jwtParser) {
        this.jwtParser = jwtParser;
    }

    @Override
    public boolean supportsParameter(MethodParameter parameter) {
        return parameter.hasParameterAnnotation(CurrentEmployeeCode.class)
                && String.class.equals(parameter.getParameterType());
    }

    @Override
    public Object resolveArgument(MethodParameter parameter,
                                  ModelAndViewContainer mavContainer,
                                  NativeWebRequest webRequest,
                                  WebDataBinderFactory binderFactory) {
        HttpServletRequest req = webRequest.getNativeRequest(HttpServletRequest.class);
        if (req == null) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "요청 컨텍스트 없음");
        }
        String header = req.getHeader("Authorization");
        if (header == null || !header.startsWith(BEARER)) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Authorization 헤더 없음");
        }
        String token = header.substring(BEARER.length()).trim();
        try {
            String noEmp = jwtParser.getNoEmp(token);
            if (noEmp == null || noEmp.isBlank()) {
                throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "noEmp 클레임 없음");
            }
            return noEmp;
        } catch (ResponseStatusException e) {
            throw e;
        } catch (Exception e) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "토큰 검증 실패");
        }
    }
}
