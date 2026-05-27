




-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-06-12
-- Description: 문자보내기 문자전송 전송결과 조회
-- 참고사항 : 해당 로그인한 사원의 전송결과 조회

-- EXEC P_CustomerSMS_문자전송_전송결과_조회 'ADMIN','20190617','20190617'
-- ==================================================
CREATE PROCEDURE [dbo].[P_CustomerSMS_문자전송_전송결과_조회]
@발신사원코드		AS VARCHAR(10)
,@발송일자시작		AS VARCHAR(8)
,@발송일자종료		AS VARCHAR(8)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			SELECT
				발신사원코드
				, 고객사발송요청코드
				, 발송종류 as 문자종류	--S:SMS,L:LMS
				,C.NM_CODE AS 문자종류명
				, 전송일자
				, 전송시간
				, 메시지
				, SUM(미전송건수) AS 미전송건수
				, SUM(전송건수) AS 전송건수
				, SUM(성공건수) AS 성공건수
				, SUM(실패건수) AS 실패건수
				, CONVERT(NUMERIC,SUM(성공건수)) * CONVERT(NUMERIC(3,1),C.STR_RELATION2) AS 정산금액	--SMS 1건 금액 : 9.6원, LMS 1건 금액 : 28.0원
			FROM
			(
			SELECT 
				발신사원코드
				, 고객사발송요청코드
				, 발송종류
				, 발송상태코드
				, 알림톡실패시문자발송결과코드
				, 알림톡실패시문자발송결과메시지
				, LEFT(중계사발송일시,8) AS 전송일자
				, 중계사발송일시 AS 전송시간
				, 메시지
				, CASE 
					WHEN 발송상태코드 = 'EW' THEN COUNT(발송상태코드) ELSE 0	--대기상태
				  END AS 미전송건수
				, CASE 
					WHEN 발송상태코드 != '' THEN COUNT(발송상태코드) ELSE 0
				  END AS 전송건수
				, CASE 
					WHEN 발송상태코드 = 'SS' THEN COUNT(발송상태코드) ELSE 0
				  END AS 성공건수
				, CASE 
					WHEN 발송상태코드 != 'SS' AND 발송상태코드 != 'EW' THEN COUNT(발송상태코드) ELSE 0
				  END AS 실패건수
			FROM 문자발송_발송결과이력 A
			inner join sy_hrcode c on a.발송종류 = c.CD_CODE and c.cl_code = 'SY67'
			WHERE 발신사원코드 = @발신사원코드
			  AND LEFT(중계사발송일시,8) BETWEEN @발송일자시작 AND @발송일자종료
			GROUP BY 발신사원코드, 고객사발송요청코드, 발송종류, LEFT(중계사발송일시,8),중계사발송일시, 메시지, 발송상태코드, 알림톡실패시문자발송결과코드, 알림톡실패시문자발송결과메시지
			) TMP
			inner join sy_hrcode c on TMP.발송종류 = c.CD_CODE and c.cl_code = 'SY67'
			GROUP BY 발신사원코드, 고객사발송요청코드, 발송종류, C.NM_CODE, 전송일자, 전송시간, 메시지, C.STR_RELATION2

			UNION ALL

			--알림톡 데이터 union
			SELECT
				발신사원코드,고객사발송요청코드,문자종류,문자종류명,전송일자,전송시간,메시지
				,SUM(미전송건수) AS 미전송건수,SUM(전송건수) AS 전송건수,SUM(성공건수) AS 성공건수,SUM(실패건수) AS 실패건수
				,SUM(정산금액) AS 정산금액
			FROM
			(
				--알림톡 발송결과 데이터
				SELECT
					발신사원코드,고객사발송요청코드,'C' as 문자종류,문자종류명,전송일자,전송시간,메시지
					,SUM(미전송건수) AS 미전송건수,SUM(전송건수) AS 전송건수,SUM(성공건수) AS 성공건수,SUM(실패건수) AS 실패건수
					,CONVERT(NUMERIC,SUM(성공건수)) * CONVERT(NUMERIC(3,1),C.STR_RELATION2) AS 정산금액
				FROM
				(
				SELECT 
					A.REQ_USR_ID AS 발신사원코드,A.TRAN_SN AS 고객사발송요청코드,CASE WHEN ISNULL(A.SMS_GB,'') = '' THEN A.CHANNEL ELSE A.SMS_GB END AS 문자종류, C.NM_CODE AS 문자종류명
					,LEFT(A.SND_DTM,8) AS 전송일자, A.SND_DTM AS 전송시간,A.SND_MSG AS 메시지
					, 0 AS 미전송건수
					, COUNT(A.TRAN_SN) AS 전송건수
					, CASE 
						WHEN A.RSLT_CD = '0000' OR A.SMS_RSLT_CD = '0' THEN COUNT(A.TRAN_SN) ELSE 0
						END AS 성공건수
					, CASE 
						WHEN A.RSLT_CD != '0000' AND A.SMS_RSLT_CD != '0' THEN COUNT(A.TRAN_SN) ELSE 0
						END AS 실패건수
				FROM MZFTSENDLOG A
				inner join sy_hrcode c on a.CHANNEL = c.CD_CODE and c.cl_code = 'SY67'
				WHERE A.REQ_USR_ID = @발신사원코드
				  AND LEFT(A.SND_DTM,8) BETWEEN @발송일자시작 AND @발송일자종료
				GROUP BY A.REQ_USR_ID,A.TRAN_SN, A.SMS_GB, A.CHANNEL, C.NM_CODE,LEFT(A.SND_DTM,8),A.SND_DTM,A.SND_MSG,A.RSLT_CD,A.SMS_RSLT_CD
				)A
				inner join sy_hrcode c on a.문자종류 = c.CD_CODE and c.cl_code = 'SY67'
				GROUP BY 발신사원코드,고객사발송요청코드,문자종류,문자종류명,전송일자,전송시간,메시지,C.STR_RELATION2

				UNION ALL

				--알림톡 발송대기 데이터
				SELECT
					발신사원코드,고객사발송요청코드,'C' as 문자종류,문자종류명,전송일자,전송시간,메시지
					,SUM(미전송건수) AS 미전송건수,SUM(전송건수) AS 전송건수,SUM(성공건수) AS 성공건수,SUM(실패건수) AS 실패건수
					,CONVERT(NUMERIC,SUM(성공건수)) * CONVERT(NUMERIC(3,1),C.STR_RELATION2) AS 정산금액
				FROM
				(
				SELECT 
					A.REQ_USR_ID AS 발신사원코드,A.TRAN_SN AS 고객사발송요청코드,CASE WHEN ISNULL(A.SMS_GB,'') = '' THEN A.CHANNEL ELSE A.SMS_GB END AS 문자종류, C.NM_CODE AS 문자종류명
					,LEFT(A.SND_DTM,8) AS 전송일자, A.SND_DTM AS 전송시간,A.SND_MSG AS 메시지
					, COUNT(A.TRAN_SN) AS 미전송건수
					, COUNT(A.TRAN_SN) AS 전송건수 
					, 0 AS 성공건수
					, 0 AS 실패건수
				FROM MZFTSENDTRAN A
				inner join sy_hrcode c on a.CHANNEL = c.CD_CODE and c.cl_code = 'SY67'
				WHERE A.REQ_USR_ID = @발신사원코드
				  AND LEFT(A.SND_DTM,8) BETWEEN @발송일자시작 AND @발송일자종료
				GROUP BY A.REQ_USR_ID,A.TRAN_SN, A.SMS_GB, A.CHANNEL, C.NM_CODE,LEFT(A.SND_DTM,8),A.SND_DTM,A.SND_MSG,A.RSLT_CD,A.SMS_RSLT_CD
				)A
				inner join sy_hrcode c on a.문자종류 = c.CD_CODE and c.cl_code = 'SY67'
				GROUP BY 발신사원코드,고객사발송요청코드,문자종류,문자종류명,전송일자,전송시간,메시지,C.STR_RELATION2
			)A
			GROUP BY 발신사원코드,고객사발송요청코드,문자종류,문자종류명,전송일자,전송시간,메시지
			ORDER BY 전송시간 DESC

			
		END

	
    --P_CustomerSMS_문자전송_전송결과_조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


