





-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-06-12
-- Description: 문자보내기 문자전송 전송결과 상세조회
-- 참고사항 : 해당 로그인한 사원의 전송결과 상세조회

-- EXEC P_CustomerSMS_문자전송_전송결과_상세조회 'A', 'ADMIN','1560749140072208','20190617'
-- ==================================================
CREATE PROCEDURE [dbo].[P_CustomerSMS_문자전송_전송결과_상세조회]
@결과구분				AS VARCHAR(1)
,@발신사원코드			AS VARCHAR(10)
,@고객사발송요청코드	AS VARCHAR(100)
,@전송일자				AS VARCHAR(8)


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			IF @결과구분 = 'W' --대기건수 상세조회
			BEGIN
				SELECT 
				'0' as YN_CHECK
				, 발신사원코드
				, 중계사발송요청코드
				, 고객사발송요청코드
				, 발송종류
				, C.NM_CODE AS 문자종류명
				, 발송상태코드
				, 알림톡실패시문자발송결과코드 AS 전송결과상태코드
				, 알림톡실패시문자발송결과메시지 AS 전송결과상태명
				, LEFT(중계사발송일시,12) AS 전송시간
				, 메시지
				, 수신번호
				, 발신번호
				, 수신설계사명
				FROM 문자발송_발송결과이력 A
				inner join sy_hrcode c on a.발송종류 = c.CD_CODE and c.cl_code = 'SY67'
				WHERE 발신사원코드 = @발신사원코드
				  AND 고객사발송요청코드 = @고객사발송요청코드
				  AND LEFT(중계사발송일시,8) = @전송일자
				  AND 발송상태코드 = 'EW'--SS:성공,EW:대기,그 외:실패

				UNION ALL
				
				SELECT 
					'0' as YN_CHECK,A.REQ_USR_ID AS 발신사원코드,'' as 중계사발송요청코드,A.TRAN_SN AS 고객사발송요청코드
					,CASE WHEN ISNULL(SMS_GB,'') = '' THEN CHANNEL ELSE SMS_GB END as 발송종류
					,C.NM_CODE as 문자종류명
					,'' AS 발송상태코드
					,CASE WHEN ISNULL(SMS_RSLT_CD,'') = '' THEN A.RSLT_CD ELSE A.SMS_RSLT_CD END AS 전송결과상태코드
					,CASE WHEN ISNULL(SMS_RSLT_CD,'') = '' THEN A.RCPT_MSG ELSE A.SMS_RCPT_MSG END AS 전송결과상태명
					,A.RCPT_DTM AS 전송시간
					,A.SND_MSG AS 메시지
					,A.PHONE_NUM AS 수신번호
					,A.SMS_SND_NUM AS 발신번호
					,HU.사원명 AS 수신설계사명
				FROM MZFTSENDTRAN A
				inner join sy_hrcode c on CASE WHEN ISNULL(SMS_GB,'') = '' THEN a.CHANNEL ELSE A.SMS_GB END = c.CD_CODE and c.cl_code = 'SY67'
				LEFT OUTER JOIN 사원마스터V HU ON A.PHONE_NUM = HU.휴대폰
				WHERE A.REQ_USR_ID = @발신사원코드
				  AND A.TRAN_SN = @고객사발송요청코드
				  AND LEFT(A.RCPT_DTM,8) = @전송일자
				GROUP BY A.REQ_USR_ID,A.TRAN_SN, A.SMS_GB, A.CHANNEL, C.NM_CODE,LEFT(A.RCPT_DTM,8),A.RCPT_DTM,A.SND_MSG,A.RSLT_CD,A.SMS_RSLT_CD,A.RCPT_MSG,A.SMS_RCPT_MSG,A.PHONE_NUM,A.SMS_SND_NUM,HU.사원명

			END	

			IF @결과구분 = 'A' --전체건수 상세조회
			BEGIN
				SELECT 
				'0' as YN_CHECK
				, 발신사원코드
				, 중계사발송요청코드
				, 고객사발송요청코드
				, 발송종류
				, C.NM_CODE AS 문자종류명
				, 발송상태코드
				, 알림톡실패시문자발송결과코드 AS 전송결과상태코드
				, 알림톡실패시문자발송결과메시지 AS 전송결과상태명
				, LEFT(중계사발송일시,12) AS 전송시간
				, 메시지
				, 수신번호
				, 발신번호
				, 수신설계사명
				FROM 문자발송_발송결과이력 A
				inner join sy_hrcode c on a.발송종류 = c.CD_CODE and c.cl_code = 'SY67'
				WHERE 발신사원코드 = @발신사원코드
				  AND 고객사발송요청코드 = @고객사발송요청코드
				  AND LEFT(중계사발송일시,8) = @전송일자

				UNION ALL
				--전송건수,성공건수,실패건수
				SELECT 
					'0' as YN_CHECK,A.REQ_USR_ID AS 발신사원코드,'' as 중계사발송요청코드,A.TRAN_SN AS 고객사발송요청코드
					,CASE WHEN ISNULL(SMS_GB,'') = '' THEN CHANNEL ELSE SMS_GB END as 발송종류
					,C.NM_CODE as 문자종류명
					,'' AS 발송상태코드
					,CASE WHEN ISNULL(SMS_RSLT_CD,'') = '' THEN A.RSLT_CD ELSE A.SMS_RSLT_CD END AS 전송결과상태코드
					,CASE WHEN ISNULL(SMS_RSLT_CD,'') = '' THEN A.RCPT_MSG ELSE A.SMS_RCPT_MSG END AS 전송결과상태명
					,A.RCPT_DTM AS 전송시간
					,A.SND_MSG AS 메시지
					,A.PHONE_NUM AS 수신번호
					,A.SMS_SND_NUM AS 발신번호
					,HU.사원명 AS 수신설계사명
				FROM MZFTSENDLOG A
				inner join sy_hrcode c on CASE WHEN ISNULL(SMS_GB,'') = '' THEN a.CHANNEL ELSE A.SMS_GB END = c.CD_CODE and c.cl_code = 'SY67'
				LEFT OUTER JOIN 사원마스터V HU ON A.PHONE_NUM = HU.휴대폰
				WHERE A.REQ_USR_ID = @발신사원코드
				  AND A.TRAN_SN = @고객사발송요청코드
				  AND LEFT(A.RCPT_DTM,8) = @전송일자
				GROUP BY A.REQ_USR_ID,A.TRAN_SN, A.SMS_GB, A.CHANNEL, C.NM_CODE,LEFT(A.RCPT_DTM,8),A.RCPT_DTM,A.SND_MSG,A.RSLT_CD,A.SMS_RSLT_CD,A.RCPT_MSG,A.SMS_RCPT_MSG,A.PHONE_NUM,A.SMS_SND_NUM,HU.사원명

				UNION ALL
				--대기건수
				SELECT 
					'0' as YN_CHECK,A.REQ_USR_ID AS 발신사원코드,'' as 중계사발송요청코드,A.TRAN_SN AS 고객사발송요청코드
					,CASE WHEN ISNULL(SMS_GB,'') = '' THEN CHANNEL ELSE SMS_GB END as 발송종류
					,C.NM_CODE as 문자종류명
					,'' AS 발송상태코드
					,CASE WHEN ISNULL(SMS_RSLT_CD,'') = '' THEN A.RSLT_CD ELSE A.SMS_RSLT_CD END AS 전송결과상태코드
					,CASE WHEN ISNULL(SMS_RSLT_CD,'') = '' THEN A.RCPT_MSG ELSE A.SMS_RCPT_MSG END AS 전송결과상태명
					,A.RCPT_DTM AS 전송시간
					,A.SND_MSG AS 메시지
					,A.PHONE_NUM AS 수신번호
					,A.SMS_SND_NUM AS 발신번호
					,HU.사원명 AS 수신설계사명
				FROM MZFTSENDTRAN A
				inner join sy_hrcode c on CASE WHEN ISNULL(SMS_GB,'') = '' THEN a.CHANNEL ELSE A.SMS_GB END = c.CD_CODE and c.cl_code = 'SY67'
				LEFT OUTER JOIN 사원마스터V HU ON A.PHONE_NUM = HU.휴대폰
				WHERE A.REQ_USR_ID = @발신사원코드
				  AND A.TRAN_SN = @고객사발송요청코드
				  AND LEFT(A.RCPT_DTM,8) = @전송일자
				GROUP BY A.REQ_USR_ID,A.TRAN_SN, A.SMS_GB, A.CHANNEL, C.NM_CODE,LEFT(A.RCPT_DTM,8),A.RCPT_DTM,A.SND_MSG,A.RSLT_CD,A.SMS_RSLT_CD,A.RCPT_MSG,A.SMS_RCPT_MSG,A.PHONE_NUM,A.SMS_SND_NUM,HU.사원명

			END	

			IF @결과구분 = 'S' --성공건수 상세조회
			BEGIN
				SELECT 
				'0' as YN_CHECK
				, 발신사원코드
				, 중계사발송요청코드
				, 고객사발송요청코드
				, 발송종류
				, C.NM_CODE AS 문자종류명
				, 발송상태코드
				, 알림톡실패시문자발송결과코드 AS 전송결과상태코드
				, 알림톡실패시문자발송결과메시지 AS 전송결과상태명
				, LEFT(중계사발송일시,12) AS 전송시간
				, 메시지
				, 수신번호
				, 발신번호
				, 수신설계사명
				FROM 문자발송_발송결과이력 A
				inner join sy_hrcode c on a.발송종류 = c.CD_CODE and c.cl_code = 'SY67'
				WHERE 발신사원코드 = @발신사원코드
				  AND 고객사발송요청코드 = @고객사발송요청코드
				  AND LEFT(중계사발송일시,8) = @전송일자
				  AND 발송상태코드 = 'SS'--SS:성공,EW:대기,그 외:실패

				UNION ALL
				
				SELECT 
					'0' as YN_CHECK,A.REQ_USR_ID AS 발신사원코드,'' as 중계사발송요청코드,A.TRAN_SN AS 고객사발송요청코드
					,CASE WHEN ISNULL(SMS_GB,'') = '' THEN CHANNEL ELSE SMS_GB END as 발송종류
					,C.NM_CODE as 문자종류명
					,'' AS 발송상태코드
					,CASE WHEN ISNULL(SMS_RSLT_CD,'') = '' THEN A.RSLT_CD ELSE A.SMS_RSLT_CD END AS 전송결과상태코드
					,CASE WHEN ISNULL(SMS_RSLT_CD,'') = '' THEN A.RCPT_MSG ELSE A.SMS_RCPT_MSG END AS 전송결과상태명
					,A.RCPT_DTM AS 전송시간
					,A.SND_MSG AS 메시지
					,A.PHONE_NUM AS 수신번호
					,A.SMS_SND_NUM AS 발신번호
					,HU.사원명 AS 수신설계사명
				FROM MZFTSENDLOG A
				inner join sy_hrcode c on CASE WHEN ISNULL(SMS_GB,'') = '' THEN a.CHANNEL ELSE A.SMS_GB END = c.CD_CODE and c.cl_code = 'SY67'
				LEFT OUTER JOIN 사원마스터V HU ON A.PHONE_NUM = HU.휴대폰
				WHERE A.REQ_USR_ID = @발신사원코드
				  AND A.TRAN_SN = @고객사발송요청코드
				  AND LEFT(A.RCPT_DTM,8) = @전송일자
				  AND (CASE WHEN ISNULL(SMS_RSLT_CD,'') = '' THEN A.RSLT_CD ELSE A.SMS_RSLT_CD END)
					  = 
					  (CASE WHEN ISNULL(SMS_RSLT_CD,'') = '' THEN '0000' ELSE '0' END)
				GROUP BY A.REQ_USR_ID,A.TRAN_SN, A.SMS_GB, A.CHANNEL, C.NM_CODE,LEFT(A.RCPT_DTM,8),A.RCPT_DTM,A.SND_MSG,A.RSLT_CD,A.SMS_RSLT_CD,A.RCPT_MSG,A.SMS_RCPT_MSG,A.PHONE_NUM,A.SMS_SND_NUM,HU.사원명

			END	

			IF @결과구분 = 'F' --실패건수 상세조회
			BEGIN
				SELECT 
				'0' as YN_CHECK
				, 발신사원코드
				, 중계사발송요청코드
				, 고객사발송요청코드
				, 발송종류
				, C.NM_CODE AS 문자종류명
				, 발송상태코드
				, 알림톡실패시문자발송결과코드 AS 전송결과상태코드
				, 알림톡실패시문자발송결과메시지 AS 전송결과상태명
				, LEFT(중계사발송일시,12) AS 전송시간
				, 메시지
				, 수신번호
				, 발신번호
				, 수신설계사명
				FROM 문자발송_발송결과이력 A
				inner join sy_hrcode c on a.발송종류 = c.CD_CODE and c.cl_code = 'SY67'
				WHERE 발신사원코드 = @발신사원코드
				  AND 고객사발송요청코드 = @고객사발송요청코드
				  AND LEFT(중계사발송일시,8) = @전송일자
				  AND (발송상태코드 != 'SS' AND 발송상태코드 != 'EW')--SS:성공,EW:대기,그 외:실패

				UNION ALL
				
				SELECT 
					'0' as YN_CHECK,A.REQ_USR_ID AS 발신사원코드,'' as 중계사발송요청코드,A.TRAN_SN AS 고객사발송요청코드
					,CASE WHEN ISNULL(SMS_GB,'') = '' THEN CHANNEL ELSE SMS_GB END as 발송종류
					,C.NM_CODE as 문자종류명
					,'' AS 발송상태코드
					,CASE WHEN ISNULL(SMS_RSLT_CD,'') = '' THEN A.RSLT_CD ELSE A.SMS_RSLT_CD END AS 전송결과상태코드
					,CASE WHEN ISNULL(SMS_RSLT_CD,'') = '' THEN A.RCPT_MSG ELSE A.SMS_RCPT_MSG END AS 전송결과상태명
					,A.RCPT_DTM AS 전송시간
					,A.SND_MSG AS 메시지
					,A.PHONE_NUM AS 수신번호
					,A.SMS_SND_NUM AS 발신번호
					,HU.사원명 AS 수신설계사명
				FROM MZFTSENDLOG A
				inner join sy_hrcode c on CASE WHEN ISNULL(SMS_GB,'') = '' THEN a.CHANNEL ELSE A.SMS_GB END = c.CD_CODE and c.cl_code = 'SY67'
				LEFT OUTER JOIN 사원마스터V HU ON A.PHONE_NUM = HU.휴대폰
				WHERE A.REQ_USR_ID = @발신사원코드
				  AND A.TRAN_SN = @고객사발송요청코드
				  AND LEFT(A.RCPT_DTM,8) = @전송일자
				  AND (CASE WHEN ISNULL(SMS_RSLT_CD,'') = '' THEN A.RSLT_CD ELSE A.SMS_RSLT_CD END)
					  != 
					  (CASE WHEN ISNULL(SMS_RSLT_CD,'') = '' THEN '0000' ELSE '0' END)
				GROUP BY A.REQ_USR_ID,A.TRAN_SN, A.SMS_GB, A.CHANNEL, C.NM_CODE,LEFT(A.RCPT_DTM,8),A.RCPT_DTM,A.SND_MSG,A.RSLT_CD,A.SMS_RSLT_CD,A.RCPT_MSG,A.SMS_RCPT_MSG,A.PHONE_NUM,A.SMS_SND_NUM,HU.사원명

			END	
		END

	
    --P_CustomerSMS_문자전송_전송결과_상세조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


