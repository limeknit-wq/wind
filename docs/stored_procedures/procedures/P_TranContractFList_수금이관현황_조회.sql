






-- ==================================================
-- Author:      김정기
-- Create date: 2020-01-23
-- Description: 수금이관 현황 조회

-- exec P_TranContractFList_수금이관현황_조회 '0000000001','01','20190401','20190422','000041','권태형','000200','김대혁','01','01'

--select * from 계약마스터2v where 증권번호 = '700016453'
--select * from 계약마스터_수금이관이력 where 증권번호 = '700016453'

-- exec P_TranContractFList_수금이관현황_조회 N'0000000000',N'01',N'20000101',N'99991231','','','','','',N''
-- exec P_TranContractFList_수금이관현황_조회 N'0000000000',N'02',N'20000101',N'99991231','','','','','',N''
-- exec P_TranContractFList_수금이관현황_조회 N'0000000000',N'01',N'20000101',N'99991231',NULL,NULL,N'A',N''
-- ==================================================
CREATE PROCEDURE [dbo].[P_TranContractFList_수금이관현황_조회]
@점포코드				VARCHAR(10)	= '' 
,@조직기준				VARCHAR(2)	= '' --01:이관받은사원조직, 02:이관보낸사원조직
,@이관일자시작			VARCHAR(8)	= '' 
,@이관일자종료			VARCHAR(8)	= '' 
,@이관보낸수금사원코드	VARCHAR(10)	= '' 
,@이관받은수금사원코드	VARCHAR(10)	= '' 
,@이관구분				VARCHAR(2)	= '' --A:본사DATE, B:사업단DATE
,@이관사유				VARCHAR(2)	= '' --IS195(수금이관사유, 01:퇴사,02:해촉,03:조직변경,04:외부기관이관)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @이관구분 = 'A' -- 본사DATE
	BEGIN	
		SELECT 
			HU2.본부명 AS 수금_본부명		, HU2.지점명 AS 수금_지점명 , C1.최종수금사원코드 AS 수금사원코드	, HU2.사원명 AS 수금_사원명	,A2.사용인코드 AS 수금_사용인코드
			, HU.본부명	AS 이전_본부명		, HU.지점명 AS 이전_지점명	, C1.이전수금사원코드 AS 이전사원코드	, HU.사원명 이전_사원명		,A.사용인코드 AS 이전_사용인코드
			, C.증권번호					, C.모집_사원명				, C.보험사명							, C.상품명 
			, C.보종코드					, C.월납P AS 납입보험료		, C.보험사환산P_1차년도 AS 환산보험료	, C.납입주기 
			, C.계약일자					, C.만기일자				, C.계약상태명							, C.수납상태 
			, C.계약자명					, C.주피보험자명			, C.최종납입일							, C.최종납입월도
		FROM	계약마스터2v (nolock) C
		INNER JOIN 계약마스터_수금이관이력 C1	ON	C.수금사원코드 = C1.최종수금사원코드 --[dbo].[P_TranContractF_수금이관_저장] 계약마스터 UPDATE 사용시 이전수금사원코드 -> 최종수금사원코드 변경
												AND C.증권번호 = C1.증권번호 
												AND C.보험사코드 = C1.보험사코드 
		LEFT OUTER JOIN 사원마스터V HU			ON	C1.이전수금사원코드 = HU.사원코드	--(이전)수금자
		LEFT OUTER JOIN 사원마스터V HU2			ON	C1.최종수금사원코드 = HU2.사원코드	--(현)수금자
		LEFT OUTER JOIN 사원_사용인코드 A		ON	C1.이전수금사원코드 = A.사원코드	AND C1.보험사코드 = A.보험사코드	AND CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN A.위촉일자  AND A.해촉일자--AND A.비고 <> 'Met Interface'	--INTERFACE 데이터 제외한 해촉일자 99991231 데이터로 사용됨.
		LEFT OUTER JOIN 사원_사용인코드 A2		ON	C1.최종수금사원코드 = A2.사원코드	AND C1.보험사코드 = A2.보험사코드	AND CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN A2.위촉일자 AND A2.해촉일자--AND A2.비고 <> 'Met Interface'	--INTERFACE 데이터 제외한 해촉일자 99991231 데이터로 사용됨.
		INNER JOIN F_ORG_TopDown(@점포코드) gr	ON	CASE WHEN @조직기준 = '01' THEN HU2.직상점포코드 
														WHEN @조직기준 = '02' THEN HU.직상점포코드 
													END	= gr.점포코드
		WHERE	C1.이관일자 BETWEEN @이관일자시작 AND @이관일자종료
		  AND	C1.이전수금사원코드 LIKE ISNULL(@이관보낸수금사원코드,'') + '%'
		  AND	C1.최종수금사원코드 LIKE ISNULL(@이관받은수금사원코드,'') + '%'
		  AND	C1.이관구분			LIKE ISNULL(@이관구분,'') + '%'
		  AND	C1.이관사유			LIKE ISNULL(@이관사유,'') + '%'


	END ELSE
	BEGIN
		SELECT 
			HU2.본부명 AS 수금_본부명		, HU2.지점명 AS 수금_지점명		, C1.최종수금사원코드 AS 수금사원코드	, HU2.사원명 AS 수금_사원명	,A2.사용인코드 AS 수금_사용인코드
			, HU.본부명	AS 이전_본부명		, HU.지점명 AS 이전_지점명		, C1.이전수금사원코드 AS 이전사원코드	, HU.사원명 이전_사원명		,A.사용인코드 AS 이전_사용인코드
			, C.증권번호					, C.모집사원명 AS 모집_사원명	, C.보험사명							, C.상품명 
			, C.보종코드					, C.납입보험료 AS 납입보험료	, 0 AS 환산보험료						, C.납입구분 AS 납입주기 
			, C.계약일자					, C.만기일자					, C.계약상태 AS 계약상태명				, C.수납상태 
			, C.계약자 AS 계약자명			, C.피보험자 AS 주피보험자명	, C.최종납입일자 AS 최종납입일			, C.최종납입월도
		FROM	계약마스터_GA_2V (nolock) C
		INNER JOIN 계약마스터_수금이관이력 C1	ON C.수금사원코드 = C1.최종수금사원코드 --[dbo].[P_TranContractF_수금이관_저장] 계약마스터 UPDATE 사용시 이전수금사원코드 -> 최종수금사원코드 변경
		AND C.증권번호 = C1.증권번호 
		AND C.보험사코드 = C1.보험사코드 
		LEFT OUTER JOIN 사원마스터V HU			ON C1.이전수금사원코드	= HU.사원코드	--(이전)수금자
		LEFT OUTER JOIN 사원마스터V HU2			ON C1.최종수금사원코드	= HU2.사원코드	--(현)수금자
		LEFT OUTER JOIN 사원_사용인코드 A		ON C1.이전수금사원코드 = A.사원코드 AND C1.보험사코드 = A.보험사코드	AND CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN A.위촉일자  AND A.해촉일자--AND A.비고 <> 'Met Interface'	--INTERFACE 데이터 제외한 해촉일자 99991231 데이터로 사용됨.
		LEFT OUTER JOIN 사원_사용인코드 A2		ON C1.최종수금사원코드 = A2.사원코드 AND C1.보험사코드 = A2.보험사코드	AND CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN A2.위촉일자 AND A2.해촉일자--AND A2.비고 <> 'Met Interface'	--INTERFACE 데이터 제외한 해촉일자 99991231 데이터로 사용됨.
		INNER JOIN F_ORG_TopDown(@점포코드) gr	ON CASE WHEN @조직기준 = '01' THEN HU2.직상점포코드 
														WHEN @조직기준 = '02' THEN HU.직상점포코드 
													END	= gr.점포코드
		WHERE	C1.이관일자 BETWEEN @이관일자시작 AND @이관일자종료
		  AND	C1.이전수금사원코드 LIKE ISNULL(@이관보낸수금사원코드,'') + '%'
		  AND	C1.최종수금사원코드 LIKE ISNULL(@이관받은수금사원코드,'') + '%'
		  AND	C1.이관구분			LIKE ISNULL(@이관구분,'') + '%'
		  AND	C1.이관사유			LIKE ISNULL(@이관사유,'') + '%'
	END
		
	
    --수금이관 현황 조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


