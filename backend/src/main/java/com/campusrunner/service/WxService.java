package com.campusrunner.service;

import com.campusrunner.config.WxProperties;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

@Service
@RequiredArgsConstructor
@Slf4j
public class WxService {

    private final WxProperties wxProperties;
    private final RestTemplate restTemplate;
    private final ObjectMapper objectMapper = new ObjectMapper();

    private static final String CODE2SESSION_URL =
            "https://api.weixin.qq.com/sns/jscode2session" +
            "?appid={appid}&secret={secret}&js_code={code}&grant_type=authorization_code";

    public String code2Session(String code) {
        String appid = wxProperties.getAppid();
        String secret = wxProperties.getSecret();

        log.info("调用微信 code2Session 接口, appid={}", appid);

        String response = restTemplate.getForObject(CODE2SESSION_URL, String.class, appid, secret, code);

        log.info("微信 code2Session 响应: {}", response);

        try {
            JsonNode json = objectMapper.readTree(response);

            if (json.has("errcode") && json.get("errcode").asInt() != 0) {
                int errcode = json.get("errcode").asInt();
                String errmsg = json.has("errmsg") ? json.get("errmsg").asText() : "未知错误";
                log.error("微信 code2Session 失败: errcode={}, errmsg={}", errcode, errmsg);
                throw new RuntimeException("微信登录失败: " + errmsg);
            }

            String openid = json.get("openid").asText();
            log.info("成功获取 openid: {}", openid);
            return openid;

        } catch (RuntimeException e) {
            throw e;
        } catch (Exception e) {
            log.error("解析微信 code2Session 响应失败", e);
            throw new RuntimeException("微信登录失败，请稍后重试", e);
        }
    }
}
