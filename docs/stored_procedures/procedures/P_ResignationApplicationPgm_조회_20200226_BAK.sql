-- =============================================
-- Author:		김정기
-- Create date: 2019.02.21
-- Description:	해촉신청서 등록

-- select * from 사원_해촉자관리
-- exec P_ResignationApplicationPgm_조회 N'S1',N'0000000000',N'20191101',N'20191107',N'',NULL,N'',N'A',NULL

-- exec P_ResignationApplicationPgm_조회 'S2','0000000001','20010111','99991221','','4','','A',''
-- exec P_ResignationApplicationPgm_조회 N'S0',NULL,NULL,NULL,NULL,N'71',NULL,NULL,NULL



-- select * from 사원마스터V where 사원코드 = 'M000003'
	
	-- 사용인코드 검증하기
	--	select B.NM_CODE,* 
	--	from 사원_사용인코드 as a
	--	LEFT OUTER JOIN
	--		SY_HRCODE as b
	--	ON	a.보험사코드 = b.CD_CODE
	--	where 사원코드 = 'M000003'
	
	--	계약건수 구하기
	--	select 보험사코드, 보험사명, COunt(*)
	--	from 계약마스터_보유계약V AS c 
	--	where 수금_사원코드 = 'M000008'
	--	AND		C.계약상태 IN ('C01','C07','C06') -- 정상, 실효, 만기
	--	AND		C.모집자구분 = '1' --대표인것만...
	--	GROUP BY 보험사코드, 보험사명

-- exec P_ResignationApplicationPgm_조회 	N'S0',NULL,NULL,NULL,NULL,N'68',NULL,NULL,NULL
-- =============================================
Create PROCEDURE [dbo].[P_ResignationApplicationPgm_조회_20200226_BAK]
	@구분				VARCHAR(2)	= ''	
	, @점포코드			VARCHAR(10)	= ''	
	, @해촉요청시작일자	VARCHAR(10)	= ''	
	, @해촉요청종료일자	VARCHAR(10)	= ''	
	, @사원코드			VARCHAR(10) = ''	
	, @해촉일련번호		INT			= 0
	, @처리상태			VARCHAR(2)  = ''
	, @조회일자구분		VARCHAR(1)  = ''
	, @해촉요청일		VARCHAR(8)  = ''
	, @사원구분			VARCHAR(3)  = ''
	, @사업단처리상태	VARCHAR(3)  = ''
	, @본사처리상태		VARCHAR(3)  = ''
AS											
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE
		@현재일자			VARCHAR(8) = ''
		,@현재년			VARCHAR(4) = ''
		,@현재월			VARCHAR(2) = ''
		,@현재일			VARCHAR(2) = ''

	--현재날자 가져오기(년,월,일 변환)
	SET @현재일자	= CONVERT(VARCHAR(8),GETDATE(),112);
	SET	@현재년		= LEFT(@현재일자,4)
	SET	@현재월		= SUBSTRING(@현재일자,5,2)
	SET	@현재일		= RIGHT(@현재일자,2)

	IF @구분 = 'S0' --해촉자신청서 팝업조회시
	BEGIN
		SELECT	 A.해촉일련번호
				, ISNULL(B.사업단명,'') + ' > ' + ISNULL(B.본부명,'') + ' > ' + ISNULL(B.지점명,'') + ' > ' + ISNULL(B.센터명,'') + ' > ' + ISNULL(B.팀명,'') AS 소속조직
				, A.사원코드
				, B.사원명
				, B.주민번호
				, B.위촉일자
				, A.해촉신청일
				, A.해촉요청일
				, A.최종해촉일
				, ISNULL(A.해촉구분,'') AS 해촉구분
				, ISNULL(A.해촉상세구분,'') AS 해촉상세구분
				, A.해촉사유
				, A.해촉서류_파일명
				, A.해촉서류_파일경로			
				, A.생보수금사원코드
				, LIFE.사원명 AS 생보수금사원명
				, A.손보수금사원코드
				, SONBO.사원명 AS 손보수금사원명
				, A.사업단_처리상태
				, A.사업단_승인사원코드
				, D.사원명 AS 사업단_승인사원명
				, A.사업단_승인일자
				, A.본사_처리상태
				, A.본사_승인사원코드
				, E.사원명 AS 본사_승인사원명
				, A.본사_승인일자
				, ISNULL(B.변액자격,'') AS 변액자격
				, A.비고
				, CASE	WHEN ISNULL(SA_DT.사대보험가입여부, '') = ''
						THEN 'F'
						ELSE SA_DT.사대보험가입여부
						END	AS 사대보험가입여부
				, SA_DT.사대보험가입일자 AS 사대보험가입일자
				, B.사원구분
				, B.직책코드
				, B.협회등록상태 AS 협회등록여부
				, SA_DT2.생보협회보험사		AS 협회생보사
				, SA_DT2.생보자격구분 		AS 협회생보사자격
				, SA_DT2.생보협회경력여부	AS 협회생보사경력
				, SA_DT2.생보협회등록일자	AS 협회생보사등록일자
				, SA_DT2.생보협회말소일자	AS 협회생보사말소일자
				, SA_DT2.손보협회보험사		AS 협회손보사
				, SA_DT2.손보자격구분 		AS 협회손보사자격  
				, SA_DT2.손보협회경력여부	AS 협회손보사경력
				, SA_DT2.손보협회등록일자	AS 협회손보사등록일자
				, SA_DT2.손보협회말소일자	AS 협회손보사말소일자
				, ISNULL(A.해촉신청서제출여부,'F')	AS 해촉신청서제출여부
				, ISNULL(A.내용증명제출여부,'F')	AS 내용증명제출여부
				, ISNULL(A.임직원원본여부,'F')		AS 임직원원본여부
				, ISNULL(A.기타서류제출여부,'F')		AS 기타서류제출여부
				, A.사업단_처리사유
				, B.협회고유번호
		FROM	사원_해촉자관리 AS A
		INNER JOIN
				사원마스터V AS B	
		ON		A.사원코드 = B.사원코드 
		--INNER JOIN
		--		F_ORG_TOPDOWN(@점포코드) AS DT
		--ON		B.직상점포코드 = DT.점포코드
		LEFT OUTER JOIN 
				사원_사용인코드 AS C
		ON		A.사원코드 = C.사원코드
		AND		C.보험사코드 = 'ISR112'
		AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자
		LEFT OUTER JOIN
				사원마스터	AS D 
		ON		A.사업단_승인사원코드 = D.사원코드
		LEFT OUTER JOIN
				사원마스터	AS E
		ON		A.본사_승인사원코드 = E.사원코드
		LEFT OUTER JOIN
				SY_HRCODE	AS F
		ON		A.해촉사유 = F.CD_CODE 
		AND		CL_CODE = 'HU228'
		LEFT OUTER JOIN
				사원마스터	AS LIFE
		ON		A.생보수금사원코드 = LIFE.사원코드
		LEFT OUTER JOIN
				사원마스터	AS SONBO
		ON		A.손보수금사원코드 = SONBO.사원코드
		LEFT OUTER JOIN
				사원_상세1 AS SA_DT
		ON		A.사원코드 = SA_DT.사원코드
		LEFT OUTER JOIN
				사원_상세2 AS SA_DT2
		ON		A.사원코드 = SA_DT2.사원코드
		WHERE	A.해촉일련번호 = @해촉일련번호
		
	END

	IF @구분 = 'S1'
	BEGIN

	-- exec P_ResignationApplicationPgm_조회 	N'S1',N'0000000000',N'20200201',N'20200224',N'M000008',NULL,NULL,N'B',NULL,N'',N'',N''
	-- 사원_해촉자관리

	/************************************************************************************/
	/***********************1.기초데이터 생성 시작***************************************/
	/************************************************************************************/

		SELECT	'' AS 선택																				
				, A.해촉일련번호														
				, B.사업단명									
				, B.본부명										
				, B.지점명										
				, B.센터명										
				, B.팀명										
				, A.사원코드									
				, B.사원명										
				, B.직급코드_new AS 직급코드					
				, B.직급명_new AS 직급명						
				, A.해촉신청일									
				, A.해촉요청일									
				, A.최종해촉일									
				, A.해촉사유									
				, A.해촉서류_파일명											
				, A.해촉서류_파일경로							
				, A.생보수금사원코드							
				, LIFE.사원명 AS 생보수금사원명						
				, A.손보수금사원코드							
				, SONBO.사원명 AS 손보수금사원명				
				, A.사업단_처리상태								
				, A.사업단_승인사원코드							
				, D.사원명 AS 사업단_승인사원명					
				, A.사업단_승인일자								
				, A.본사_처리상태								
				, A.본사_승인사원코드							
				, E.사원명 AS 본사_승인사원명					
				, A.본사_승인일자								
				, B.변액자격									
				--, C.보험사코드								
				, CONVERT(BIGINT,0) AS 계약건수					
				, B.사원구분									
				, B.직책코드									
				, A.해촉구분									
				, A.해촉상세구분								
				, A.해촉신청서제출여부							
				, A.내용증명제출여부							
				, A.임직원원본여부
				, A.기타서류제출여부
				, DT.순서3										
				, SA_DT2.생보협회말소일자	AS 협회생보사말소일자	  
				, SA_DT2.손보협회말소일자	AS 협회손보사말소일자
				, A.비고	
		INTO	#해촉사원_기초데이터								  
		FROM	사원_해촉자관리 AS A									
		INNER JOIN														
				사원마스터V AS B	
		ON		A.사원코드 = B.사원코드 
		INNER JOIN
				F_ORG_TOPDOWN(@점포코드) AS DT
		ON		B.직상점포코드 = DT.점포코드
		LEFT OUTER JOIN
				사원마스터	AS D 
		ON		A.사업단_승인사원코드 = D.사원코드
		LEFT OUTER JOIN
				사원마스터	AS E
		ON		A.본사_승인사원코드 = E.사원코드
		LEFT OUTER JOIN
				SY_HRCODE	AS F
		ON		A.해촉사유 = F.CD_CODE 
		AND		CL_CODE = 'HU228'
		LEFT OUTER JOIN
				사원마스터	AS LIFE
		ON		A.생보수금사원코드 = LIFE.사원코드
		LEFT OUTER JOIN
				사원마스터	AS SONBO
		ON		A.손보수금사원코드 = SONBO.사원코드
		LEFT OUTER JOIN
				사원_상세1 AS SA_DT
		ON		A.사원코드 = SA_DT.사원코드
		LEFT OUTER JOIN
				사원_상세2 AS SA_DT2
		ON		A.사원코드 = SA_DT2.사원코드
		WHERE	(CASE WHEN @조회일자구분 = 'A' THEN A.해촉요청일
					  WHEN @조회일자구분 = 'B' THEN A.해촉신청일
					  ELSE A.최종해촉일 END) BETWEEN @해촉요청시작일자 AND @해촉요청종료일자
		AND		CASE WHEN @사원구분 = '' THEN '1' ELSE B.사원구분	END
		=		CASE WHEN @사원구분 = '' THEN '1' ELSE @사원구분	END

		AND		CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드	END
		=		CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드	END
		--AND		ISNULL(A.사업단_처리상태,'')	LIKE '%' + @사업단처리상태 + '%'
		--AND		ISNULL(A.본사_처리상태,'')		LIKE '%' + @본사처리상태 + '%'
		AND		CASE WHEN @사업단처리상태 = '' THEN '1' ELSE ISNULL(A.사업단_처리상태, '')	END
		=		CASE WHEN @사업단처리상태 = '' THEN '1' ELSE @사업단처리상태	END
		
		AND		CASE WHEN @본사처리상태 = '' THEN '1' ELSE ISNULL(A.본사_처리상태, '')	END
		=		CASE WHEN @본사처리상태 = '' THEN '1' ELSE @본사처리상태	END

		/************************************************************************************/
		/***********************1.기초데이터 생성 끝*****************************************/
		/************************************************************************************/

		/************************************************************************************/
		/***********************2.계약건수 업데이트 시작*************************************/
		/************************************************************************************/

		-- exec P_ResignationApplicationPgm_조회 N'S1',N'0000000000',N'20191101',N'20191107',N'',NULL,N'',N'A',NULL



		UPDATE	A
		SET		계약건수 = B.계약건수
		FROM	#해촉사원_기초데이터 AS A
		INNER JOIN (
						SELECT	A.사원코드
								,A.해촉일련번호
								,COUNT(*) AS 계약건수
						FROM	#해촉사원_기초데이터 AS A
						LEFT OUTER JOIN 
								사원_사용인코드 AS B (NOLOCK)
						ON		A.사원코드 = B.사원코드
						AND	CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN B.위촉일자 AND B.해촉일자
						--INNER JOIN
						--		계약마스터_보유계약V AS C (NOLOCK)
						--ON		A.사원코드 = C.수금_사원코드 
						----AND	B.보험사코드 = C.보험사코드
						--AND	C.계약상태 IN ('C01','C07','C06') -- 정상, 실효, 만기
						--AND	C.모집자구분 = '1' --대표인것만...
						INNER JOIN
								계약마스터 AS C (NOLOCK)
						ON		A.사원코드 = C.수금사원코드 
						AND		B.보험사코드 = C.보험사코드
						AND		C.계약상태 = 'C01' -- 정상, 실효, 만기
						GROUP BY A.사원코드, A.해촉일련번호
					) AS B ON A.사원코드 = B.사원코드

		
		/************************************************************************************/
		/***********************2.계약건수 업데이트 끝***************************************/
		/************************************************************************************/
		
		/************************************************************************************/
		/***********************99.결과******************************************************/
		/************************************************************************************/
		SELECT * 
		FROM #해촉사원_기초데이터
		ORDER BY 본사_처리상태 ASC, 순서3, 사원구분, 사원코드

		
	END


	--	exec P_ResignationApplicationPgm_조회 'S2','0000000001','20010111','99991221','','1','','A',''

	--		생보			손보
	--		M215120			M610079

	--		selecT	F.사원명 AS 생보
	--				,G.사원명 AS 손보
	--				,C.* 
	--		from 사원_해촉자관리 AS C
	--		LEFT OUTER JOIN
	--				사원마스터 AS F
	--		ON		C.생보수금사원코드 = F.사원코드
	--		LEFT OUTER JOIN
	--				사원마스터 AS G
	--		ON		C.손보수금사원코드 = G.사원코드
	--		
	--		select * from 사원_사용인코드 where 사원코드 = 'M215120' order by 보험사코드
	--		select B.NM_CODE, A.* 
	--		from 사원_사용인코드 AS A
	--		LEFT OUTER JOIN
	--			SY_HRCODE AS B
	--		ON	a.보험사코드 = B.CD_CODE
	--		aND	CL_CODE = 'IS01'
	--		where 사원코드 = 'M610079' order by 보험사코드

	IF @구분 = 'S2'
	BEGIN

		-- 협회등록때문에 잠시 주석
		-- select * From 사원마스터V where 사원코드 = ''
		-- select 생보사,생보사자격,손보사,손보사자격,협회고유번호,협회등록상태,*	From 사원마스터 
		-- select 생보유자격여부,손보유자격여부,*			From 사원_상세1 
		-- select 생보협회등록일자,손보협회등록일자,*		From 사원_상세2 
		-- exec P_ResignationApplicationPgm_조회 N'S2',NULL,NULL,NULL,NULL,N'4'
		
		/************************************************************************************/
		/***********************1.기초데이터 생성 시작***************************************/
		/************************************************************************************/
		SELECT	A.해촉일련번호
				, A.사원코드 AS 해촉사원코드
				, B.보험사코드
				, D.NM_CODE AS 보험사명
				, B.사용인코드
				, B.위촉일자
				, CASE WHEN B.해촉일자 = '99991231' 
					   THEN '' 
					   ELSE B.해촉일자 
				  END AS 해촉일자
				, CASE WHEN ISNULL(A.본사_승인사원코드,'')		<> '' THEN 'Y' ELSE 'N' END AS 본사_승인여부
				, CASE WHEN ISNULL(A.사업단_승인사원코드,'')	<> '' THEN 'Y' ELSE 'N' END AS 사업단_승인여부
				, CONVERT(BIGINT,0) AS 계약건수
				, CASE WHEN LEFT(B.보험사코드,4) = 'ISR1' THEN E.생보사 ELSE E.손보사 END AS 협회등록보험사
				, CASE WHEN LEFT(B.보험사코드,4) = 'ISR2' THEN E.생보사자격 ELSE E.손보사자격 END AS 협회등록자격
				, E.변액자격
				, D.NO_SORT AS 보험사순서
		INTO	#TMP -- drop table #TMP
		FROM	사원_해촉자관리_상세 AS C (NOLOCK)
		LEFT OUTER JOIN 
				사원_해촉자관리 AS A (NOLOCK)
		ON		C.해촉일련번호 = A.해촉일련번호
		AND		C.해촉사원코드 = A.사원코드
		LEFT OUTER JOIN 
				사원_사용인코드 AS B (NOLOCK)
		ON		C.해촉사원코드 = B.사원코드
		AND		C.보험사코드 = B.보험사코드
		AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN B.위촉일자 AND B.해촉일자
		LEFT OUTER JOIN
				SY_HRCODE AS D (NOLOCK)
		ON		B.보험사코드 = D.CD_CODE 
		AND		CL_CODE = 'IS01'
		LEFT OUTER JOIN
				사원마스터 AS E
		ON		C.해촉사원코드 = E.사원코드
		WHERE	C.해촉일련번호 = @해촉일련번호


		
		--select * From SY_HRCODE where CL_CODE = 'IS01'
		--	select top 1000 * from 사원_사용인코드 c where c.사원코드 = 'M000093' AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN 위촉일자 AND 해촉일자
		
		/************************************************************************************/
		/***********************1.기초데이터 생성 끝*****************************************/
		/************************************************************************************/
		
		/************************************************************************************/
		/***********************2.계약건수 카운트 시작***************************************/
		/************************************************************************************/
		UPDATE	A
		SET		계약건수 = B.계약건수
		FROM	#TMP AS A
		INNER JOIN (
						SELECT	A.보험사코드
								,A.해촉사원코드
								,COUNT(*) AS 계약건수
						FROM	#TMP AS A
						iNNER JOIN 
								계약마스터 AS C (NOLOCK)
						ON		A.해촉사원코드 = C.수금사원코드 
						AND		A.보험사코드 = C.보험사코드
						AND		C.계약상태 = 'C01' -- 정상
						GROUP BY A.보험사코드, A.해촉사원코드
					) AS B ON A.해촉사원코드 = B.해촉사원코드 AND A.보험사코드 = B.보험사코드
		/************************************************************************************/
		/***********************2.계약건수 카운트 끝*****************************************/
		/************************************************************************************/		
		
		
		/************************************************************************************/
		/***********************3.그리드에 필요한 컬럼 시작**********************************/
		/************************************************************************************/				
		SELECT	 A.해촉일련번호
				, A.해촉사원코드
				, A.보험사코드
				, A.보험사명
				, A.사용인코드
				, A.위촉일자
				, A.해촉일자
				, CASE WHEN ISNULL(B.수금이관_계약건수,'') = '' THEN A.계약건수 ELSE B.수금이관_계약건수 END  AS 수금이관_계약건수
				
				, CASE WHEN ISNULL(B.수금이관대상자_사원코드,'') = '' 
					   THEN (CASE WHEN LEFT(A.보험사코드,4) = 'ISR1'
								  THEN C.생보수금사원코드 
								  ELSE C.손보수금사원코드 
								  END) 
					   ELSE B.수금이관대상자_사원코드 
					   END  
					   AS 수금이관대상자_사원코드
				
				, CASE WHEN ISNULL(DT.사원명,'') = '' 
					   THEN (CASE WHEN LEFT(A.보험사코드,4) = 'ISR1'
								  THEN F.사원명 
								  ELSE G.사원명 
								  END) 
					   ELSE DT.사원명 
					   END  
					   AS 수금이관대상자_사원명
		
				, A.본사_승인여부
				, A.사업단_승인여부
				, A.협회등록보험사
				, A.협회등록자격
				, A.변액자격
				, DT.변액자격 AS 수금인변액자격
				, CASE WHEN ISNULL(B.수금이관대상자_사원코드,'') = '' 
					   THEN 'Y'
					   ELSE 'N'
					   END AS 수금이관대상자_초기여부
				,CASE WHEN ISNULL(B.전권이관여부, '') = '' THEN 'Y' ELSE B.전권이관여부 END AS 전권이관여부
				--, CONVERT(VARCHAR(10),'') AS 수금이관대상자_사용인코드
				, B.수금이관대상자_사용인코드
				, 보험사순서
				, H.STR_RELATION7 AS 보험사별수금방법
		INTO	#TMP_결과
		FROM	#TMP AS A
		LEFT OUTER JOIN 
				사원_해촉자관리_상세 AS B
		ON		A.해촉일련번호 = B.해촉일련번호 
		AND		A.해촉사원코드 = B.해촉사원코드
		AND		A.보험사코드 = B.보험사코드
		LEFT OUTER JOIN
				사원_해촉자관리 AS C
		ON		A.해촉일련번호 = C.해촉일련번호 
		AND		A.해촉사원코드 = C.사원코드	
		LEFT OUTER JOIN
				사원마스터 AS F
		ON		C.생보수금사원코드 = F.사원코드
		LEFT OUTER JOIN
				사원마스터 AS G
		ON		C.손보수금사원코드 = G.사원코드
		LEFT OUTER JOIN
				사원마스터 AS DT
		ON		B.수금이관대상자_사원코드 = DT.사원코드
		LEFT OUTER JOIN
				SY_HRCODE AS SY_LIFE
		ON		A.보험사코드 = SY_LIFE.CD_CODE
		AND		SY_LIFE.CL_CODE = 'IS01'
		AND		SY_LIFE.STR_RELATION2 = 'L'
		LEFT OUTER JOIN
				SY_HRCODE AS SY_SONBO
		ON		A.보험사코드 = SY_SONBO.CD_CODE
		AND		SY_SONBO.CL_CODE = 'IS01'
		AND		SY_SONBO.STR_RELATION2 = 'N'
		LEFT OUTER JOIN
				SY_HRCODE AS H
		ON		A.보험사코드 = H.CD_CODE
		AND		H.CL_CODE = 'IS01'
		/************************************************************************************/
		/***********************3.그리드에 필요한 컬럼 끝************************************/
		/************************************************************************************/
		
		/************************************************************************************/
		/**********************************4.결과********************************************/
		/************************************************************************************/
		---- 상단 그리드에서 입력한 생보수금자와 손보 수금자에 사용이 코드 셋팅
		--UPDATE	A
		--SET		수금이관대상자_사용인코드 = C.사용인코드
		--FROM	#TMP_결과 AS A
		--LEFT OUTER JOIN
		--		사원_사용인코드 AS C
		--ON		A.수금이관대상자_사원코드 = C.사원코드
		--AND		A.보험사코드 = C.보험사코드
		--AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자
		
		
		--결과
		SELECT * FROM #TMP_결과 ORDER BY 보험사순서

		
		
	END

	--IF @구분 = 'RE'
	--BEGIN
	--	SELECT	'' AS 선택
	--			, A.해촉일련번호
	--			, B.본부명
	--			, B.지점명
	--			, C.사용인코드
	--			, A.사원코드
	--			, B.사원명
	--			, B.권한명 AS 직책
	--			, B.위촉일자
	--			, A.해촉사유			
	--			, A.해촉신청일
	--			, A.해촉요청일
	--			, A.최종해촉일
	--			, A.처리상태
	--			, A.승인사원코드
	--			, A.해촉서류_파일명
	--			, A.해촉서류_파일경로
	--			, A.미환수금액
	--			, oj.등록지사코드 as MLK지사코드
	--			, LEFT(B.주민번호,6) AS 생년월일
	--			, B.위촉차월수
	--			, B.Mentor사번
	--			, D.사원명 AS Mentor명
	--			, E.사용인코드 AS Mentor사용인코드
	--			, F.NM_CODE AS 해촉사유명
	--			, '' AS 비고
	--			, CASE WHEN ISNULL(G.해촉유예,'') = '' THEN 'N' ELSE 'Y' END AS 최저업적미달여부
	--			--, ISNULL(G.해촉유예,'') AS 최저업적미달여부
	--			, @현재년+'년 '+@현재월+'월 '+@현재일+' 일' AS 현재_년월일
	--	FROM	사원_해촉자관리 AS A (NOLOCK)
	--	INNER JOIN 
	--			사원마스터V AS B (NOLOCK) 
	--	ON		A.사원코드 = B.사원코드 
	--	INNER JOIN 
	--			F_ORG_TOPDOWN(@점포코드) AS DT
	--	ON		B.직상점포코드 = DT.점포코드
	--	left outer join 점포_원수사등록지사코드 oj(nolock) on B.지점 = oj.점포코드 and oj.보험사코드 = 'ISR112'
	--	LEFT OUTER JOIN 
	--			사원_사용인코드 AS C (NOLOCK)
	--	ON		A.사원코드 = C.사원코드
	--	AND		C.보험사코드 = 'ISR112'
	--	AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자
	--	LEFT OUTER JOIN	사원마스터V AS D ON B.Mentor사번 = D.사원코드
	--	LEFT OUTER JOIN
	--			사원_사용인코드 AS E 
	--	ON		B.Mentor사번 = E.사원코드
	--	AND		E.보험사코드 = 'ISR112'
	--	AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자
	--	LEFT OUTER JOIN
	--			sy_hrcode AS F
	--	ON		A.해촉사유 = F.CD_CODE 
	--	AND		CL_CODE = 'HU228'
	--	LEFT OUTER JOIN
	--			사원_최저업적대상 AS G
	--	ON		A.사원코드 = G.사원코드
	--	AND		LEFT(A.해촉신청일,6) = G.기준년월
	--	WHERE	A.해촉요청일 = @해촉요청일
	--	AND		A.처리상태 LIKE @처리상태 + '%'
	--	AND		A.사원코드 LIKE @사원코드 + '%'
	--	ORDER BY DT.순서3, A.해촉요청일 DESC
	--
	--END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
