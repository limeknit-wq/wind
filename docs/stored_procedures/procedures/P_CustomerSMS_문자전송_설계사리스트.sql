-- =============================================
-- Author:		김진영
-- Create date: 2019/ 04 / 18
-- Description:	문자전송 - 설계사리스트

-- P_CustomerSMS_문자전송_설계사리스트 '0000000001','','20190612','20190612','101','','','이름','이영섭'
-- =============================================
CREATE PROCEDURE [dbo].[P_CustomerSMS_문자전송_설계사리스트]
 @점포코드			AS	NVARCHAR(10)
 ,@위해촉구분		AS	VARCHAR(4)
 ,@위해촉일자시작	AS	VARCHAR(8)
 ,@위해촉일자종료	AS	VARCHAR(8)
 ,@재직구분			AS	VARCHAR(10)
 ,@직급코드			AS	VARCHAR(10)
 ,@직책코드			AS	NVARCHAR(10)
 ,@이름휴대폰구분	AS	VARCHAR(6)
 ,@이름휴대폰		AS	VARCHAR(20)
AS
BEGIN
 
	SET NOCOUNT ON;
	
	-- 그룹 조회
--SELECT '- 전체 -' NM_GROUP,0 SEQ_GROUP,0 NO_SORT
--	
--UNION ALL
--
--
--SELECT DISTINCT NM_GROUP, SEQ_GROUP,NO_SORT
--FROM IS_CUSTOMERGROUP
--WHERE NO_EMP = @관리사원코드

	-- 고객리스트

	SELECT	0			AS 체크
	,		A.본부명
	,		A.지점명
	,		A.사원코드	AS 설계사사원코드
	,		A.사원명	AS 설계사명
	,		REPLACE(A.휴대폰,'*','') AS 휴대폰
	,		A.권한명
	,		H.NM_CODE AS 재직
	,		A.재직상세 AS 재직상세코드
	,		A.직급명_new AS 직급
	,		A.직급코드_new
	,		A.직책명_new AS 직책
	,		A.직책코드
	,		A.위촉일자
	,		A.해촉일자
								
			
	FROM	사원마스터V A
			INNER JOIN F_ORG_TopDown_현시점(@점포코드) C	ON A.직상점포 = C.점포코드
			inner join sy_hrcode h on a.재직상세 = h.CD_CODE and h.cl_code = 'HU212'
	WHERE	ISNULL(A.휴대폰,'') <> ''				-- 휴대폰번호 없는 고객 제외
	AND		LEN(REPLACE(A.휴대폰,'*','')) > 10		-- 휴대폰번호 잘못들어간 고객 제외
	--AND		A.본부 <> '0000000180' --본사아닌사람들
	AND		직책코드_new LIKE @직책코드 + '%'
	AND		직급코드_new LIKE @직급코드 + '%'
	AND		재직상세 LIKE @재직구분 + '%'
	AND		(CASE 
				WHEN ISNULL(@위해촉구분,'') = '위촉' THEN 위촉일자
				WHEN ISNULL(@위해촉구분,'') = '해촉' THEN 해촉일자
				WHEN ISNULL(@위해촉구분,'') = '' THEN 1
			END) 
			BETWEEN
			(CASE 
				WHEN ISNULL(@위해촉구분,'') = '위촉' THEN @위해촉일자시작
				WHEN ISNULL(@위해촉구분,'') = '해촉' THEN @위해촉일자시작
				WHEN ISNULL(@위해촉구분,'') = '' THEN 1
			END)
			AND
			(CASE 
				WHEN ISNULL(@위해촉구분,'') = '위촉' THEN @위해촉일자종료
				WHEN ISNULL(@위해촉구분,'') = '해촉' THEN @위해촉일자종료
				WHEN ISNULL(@위해촉구분,'') = '' THEN 1
			END)
	AND		(CASE 
				WHEN ISNULL(@이름휴대폰구분,'') = '이름'	THEN 사원명
				WHEN ISNULL(@이름휴대폰구분,'') = '휴대폰'	THEN 휴대폰
				WHEN ISNULL(@위해촉구분,'') = '' THEN '1'
			END) 
			LIKE
			(CASE 
				WHEN ISNULL(@이름휴대폰구분,'') = '이름'	THEN @이름휴대폰 +'%'
				WHEN ISNULL(@이름휴대폰구분,'') = '휴대폰'	THEN @이름휴대폰 +'%'
				WHEN ISNULL(@위해촉구분,'') = '' THEN '1'
			END)
			
	ORDER BY 순서3

	

END

