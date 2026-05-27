-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.25
-- Description:	보험사전산신청 리포트 출력

-- EXEC P_InsureComputerSystemReq_보험사전산_리포트 '3265'


-- =============================================
CREATE PROCEDURE [dbo].[P_InsureComputerSystemReq_보험사전산_리포트]
@Arg1		AS BIGINT

AS
BEGIN
	 
	 

	SET NOCOUNT ON;

	SELECT		'OOGA'+CONVERT(NVARCHAR(4), IC.등록일자, 23) +'-' +CONVERT(NVARCHAR, IC.일련번호) 	AS 문서번호

				, IC.보험사													AS 수신
				, CONVERT(NVARCHAR(10), GETDATE(), 23)						AS 일자
				, IC.보험사수신인											AS 참조
				, IC.요청담당자												AS 담당
				, '전산기기　'+HR.NM_CODE+'　요청'							AS 제목			
				, HR.NM_CODE												AS 요청형태
				
				, IC.점포코드												AS 점포코드
				, CM.점포명												AS 점포명
				, (CASE WHEN ISNULL(IC.변경후주소,'') = '' THEN  IC.기본주소  ELSE  IC.변경후주소 END)	AS 주소
				,IC.요청일													AS 요청일

				, IC.요청담당자전화번호	AS 연락처1
				, (CASE WHEN ISNULL(CT.유선전화번호,'') = '' THEN CT.인터넷전화번호 ELSE CT.유선전화번호 END)	AS 연락처2
				, IC.피씨
				, IC.프린터
				, IC.회선

				, IC.비고 									AS 보험사_비고
				, ISNULL(IC.기본주소, '')					AS 기본주소
				, ISNULL(IC.변경후주소, '')					AS 변경후주소
			 
		FROM	점포_보험사전산신청		IC	
				INNER JOIN 점포마스터	CM	ON IC.점포코드 = CM.점포코드
				INNER JOIN SY_HRCODE	HR  ON HR.CL_CODE = 'HU91' AND IC.요청형태 = HR.CD_CODE
				LEFT OUTER JOIN	 점포_통신기기 CT ON IC.점포코드 = CT.점포코드 

		WHERE	IC.일련번호 = @Arg1
	 
END

