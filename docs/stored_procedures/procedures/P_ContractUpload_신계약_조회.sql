
 

-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.08.16
-- Description: 
--   P_ContractUpload_신계약_조회 '0000000001','20190801','20190826','1'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_신계약_조회]
	@점포코드			VARCHAR(10)		= ''
	,@계약일자시작		VARCHAR(8)		= ''
	,@계약일자종료		VARCHAR(8)		= ''
	,@조회구분			VARCHAR(1)		
	-- 조회구분
	-- 0 : 수기입력건(OM이 계약_수기입력계약 테이블에 입력한 자료
	-- 1 : 합산건(업로드계약Merge합산조회(신계약마스터) + 계약_수기입력계약 => 중복제거한 결과를 보여주면됨.


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	IF(@조회구분 = '0')--신계약 수기등록 조회
	BEGIN
		SELECT 
			HU.본부,HU.본부명,HU.지점,HU.지점명,HU.팀,HU.팀명,hu.직책코드_new as 직책코드,hu.직책명_new as 직책명,계약일자		, 보험사코드		
			,b1.NM_CODE AS 보험사명, 증권번호		, 보험사구분
			, CASE	WHEN b1.STR_RELATION2 = 'L' THEN '생보'
					WHEN b1.STR_RELATION2 = 'N' THEN '손보'
				END AS 보험사구분명	, 모집사원코드, HU.사원명
			, 상품명					, 보종코드							, '' AS 보종명		, 본인계약여부	, A.보험사1차년환산			, 납입방법					
			, A.모집자구분
			, 쉐어율 					, 1 * (쉐어율 / 100.0) AS 건수		, 합계보험료		, MIP			, MC						, 조정율					
			, A.등록사원코드			, '수기등록' AS DATA구분			, A.등록일자		, A.수정사원코드, A.수정일자
		FROM 계약_수기입력계약 A
		INNER JOIN 사원마스터v HU				on A.모집사원코드		= hu.사원코드 
		INNER JOIN F_ORG_TopDown(@점포코드) ORG on hu.직상점포코드	= org.점포코드		--조직별
		LEFT OUTER JOIN SY_HRCODE b1			on A.보험사코드 = b1.cd_code and b1.cl_code = 'IS01' --원수사
		WHERE 계약일자 BETWEEN @계약일자시작 AND @계약일자종료
		ORDER BY 보험사코드, 증권번호, 본부, 지점, 모집사원코드
	END

	IF(@조회구분 = '1')--신계약 수기등록+엑셀업로드 데이터 조회
	BEGIN
		SELECT
		*
		FROM
		(
			SELECT 
				HU.본부					,HU.본부명						,HU.지점						,HU.지점명					,HU.팀
				,HU.팀명				,hu.직책코드_new as 직책코드	,hu.직책명_new as 직책명		,A.계약일자					, A.보험사코드		
				,b1.NM_CODE AS 보험사명	, A.증권번호					,b1.STR_RELATION2 AS 보험사구분 
				, CASE	WHEN b1.STR_RELATION2 = 'L' THEN '생보'
						WHEN b1.STR_RELATION2 = 'N' THEN '손보'
				  END AS 보험사구분명		
				, 모집사원코드					, HU.사원명						, A.상품명						, A.보종코드				, '' AS 보종명
				, 본인계약여부					, A.보험사1차년환산				, A.납입방법					, A.모집자구분
				, 쉐어율						, 1 * (쉐어율 / 100.0) AS 건수	, 합계보험료					, MIP							, MC						 
				, CASE 
					WHEN A.조정율 = 0 THEN A.조정율
					WHEN ISNULL(A.조정율,0) = 0 THEN 1 ELSE A.조정율
				  END AS 조정율					
				, A.등록사원코드				, '수기등록' AS DATA구분		, A.등록일자					, A.수정사원코드			, A.수정일자
			FROM 계약_수기입력계약 A 
			INNER JOIN 사원마스터v HU				on A.모집사원코드		= hu.사원코드 
			INNER JOIN F_ORG_TopDown(@점포코드) ORG on hu.직상점포코드	= org.점포코드		--조직별
			LEFT OUTER JOIN SY_HRCODE b1			on A.보험사코드 = b1.cd_code and b1.cl_code = 'IS01' --원수사
			WHERE A.계약일자 BETWEEN @계약일자시작 AND @계약일자종료

			UNION ALL

			SELECT 
				HU.본부								,HU.본부명						,HU.지점					,HU.지점명					,HU.팀
				,HU.팀명							,hu.직책코드_new as 직책코드	,hu.직책명_new as 직책명	,A.계약일자					, A.보험사코드		
				,b1.NM_CODE AS 보험사명				, A.증권번호					,b1.STR_RELATION2 AS 보험사구분
				, CASE	WHEN b1.STR_RELATION2 = 'L' THEN '생보'
						WHEN b1.STR_RELATION2 = 'N' THEN '손보'
				  END AS 보험사구분명	
				, SH.사원코드 AS 모집사원코드					, HU.사원명						, A.상품명					, A.보종코드				, '' AS 보종명
				, --case 
					--when B.본인계약정보 <> 1 then 'N' else 'Y'
				  --end AS 
				  '' 본인계약여부	
				, A.보험사환산P_1차년도 as 보험사1차년환산 --1차년MC = 보험사1차년환산 * 조정율
				, CASE 
					WHEN ISNULL(A.납입방법,'') = '' THEN '월납' 
					WHEN A.납입방법 = '연납' OR A.납입방법 = '12월납' OR A.납입방법 = '년납' THEN '연납' 
					ELSE A.납입방법 
				  END AS 납입방법
				, SH.모집자구분			
				, SH.공유율 AS 쉐어율		
				, 1 * (SH.공유율 / 100.0) AS 건수
				, A.원보험료 AS 합계보험료	
				--, A.월납환산P AS MIP				
				--, A.MC_1차년도 AS MC
				
						,CASE WHEN (A.납입방법 = '월납')
						THEN
						ISNULL(((
								  ROUND((CASE	A.납입방법	WHEN '월납' THEN A.원보험료
															WHEN '2월납'	THEN FLOOR(A.원보험료 / 2)
															WHEN '3월납'	THEN FLOOR(A.원보험료 / 3)
															WHEN '4월납'	THEN FLOOR(A.원보험료 / 4)
															WHEN '6월납'	THEN FLOOR(A.원보험료 / 6)
															WHEN '8월납'	THEN FLOOR(A.원보험료 / 8)
															WHEN '36회납'	THEN FLOOR(A.원보험료 / 36)
															WHEN '연납'		THEN FLOOR(A.원보험료 / 12)
															WHEN '년납'		THEN FLOOR(A.원보험료 / 12)
															WHEN '일시납'	THEN FLOOR(A.원보험료 / 100)
															ELSE 0 END) * (SH.공유율 / 100), 0)
								)), 0) 
						ELSE 0 END AS MIP
					,ISNULL(((ROUND((A.MC_1차년도 * (SH.공유율 / 100)), 0))), 0) AS MC 
					
				, CASE 
					WHEN K.조정율 = 0 THEN K.조정율
					WHEN ISNULL(K.조정율,0) = 0 THEN 1 ELSE K.조정율
				  END AS 조정율
				, A.등록사원코드			
				, '엑셀업로드' AS DATA구분	
				, A.등록일자	
				, A.수정사원코드					
				, A.수정일자 
			FROM 신계약마스터 A
			--INNER JOIN 계약마스터_보유계약V B on A.보험사코드 = B.보험사코드 AND A.증권번호 = B.증권번호
			INNER JOIN
						수수료공유자 AS SH
				ON		A.보험사코드 = SH.보험사코드
				AND		A.증권번호 = SH.증권번호 

			INNER JOIN 사원마스터v HU				on SH.사원코드		= hu.사원코드 
			INNER JOIN F_ORG_TopDown(@점포코드) ORG on hu.직상점포코드	= org.점포코드		--조직별
			left outer JOIN FAV5_ISRBOJONG_KRATE K on A.보종코드 = k.보종코드 and A.보험사코드 = K.보험사코드 and k.적용년월종료 = '999912'
			LEFT OUTER JOIN SY_HRCODE b1			on A.보험사코드 = b1.cd_code and b1.cl_code = 'IS01' --원수사
			
			WHERE A.계약일자 BETWEEN @계약일자시작 AND @계약일자종료
			  AND A.접수상태 = '접수'	--접수상태 : 접수, 정산 중 접수만 출력
			  and A.계약상태 NOT IN ('C02', 'C04')
		)TMP
		ORDER BY DATA구분, 보험사코드, 증권번호, 본부, 지점, 모집사원코드, 모집자구분
	END
	
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

/*
   select * from #tmp  

   	SELECT	SH.사원코드 AS 모집인사원코드
					,SH.보험사코드
					,G.보종코드
					,(CASE WHEN LEFT(SH.보험사코드, 4) = 'ISR1' THEN 'L' ELSE 'N' END) AS 생손보구분
					,G.납입방법
					, (1 * (SH.공유율 / 100.0)) AS 건수
					/*,ISNULL(SUM((
								  ROUND((CASE	G.납입방법	WHEN '월납' THEN G.원보험료
															WHEN '2월납'	THEN FLOOR(G.원보험료 / 2)
															WHEN '3월납'	THEN FLOOR(G.원보험료 / 3)
															WHEN '4월납'	THEN FLOOR(G.원보험료 / 4)
															WHEN '6월납'	THEN FLOOR(G.원보험료 / 6)
															WHEN '8월납'	THEN FLOOR(G.원보험료 / 8)
															WHEN '36회납'	THEN FLOOR(G.원보험료 / 36)
															WHEN '연납'		THEN FLOOR(G.원보험료 / 12)
															WHEN '년납'		THEN FLOOR(G.원보험료 / 12)
															WHEN '일시납'	THEN FLOOR(G.원보험료 / 100)
															ELSE 0 END) * (SH.공유율 / 100), 0)
								)), 0) AS MIP
								*/
					,ISNULL( ((ROUND((G.MC_1차년도 * (SH.공유율 / 100)), 0))), 0) AS MC 
			FROM	신계약마스터 AS G
				INNER JOIN
						수수료공유자 AS SH
				ON		G.보험사코드 = SH.보험사코드
				AND		G.증권번호 = SH.증권번호 
			WHERE	LEFT(G.계약일자, 6) = '201908'
			and    G.접수상태 =  '접수'
			AND		G.계약상태 NOT IN ('C02', 'C04')
			--AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
			-- GROUP BY SH.사원코드, SH.보험사코드, G.보종코드, G.납입방법

*/
