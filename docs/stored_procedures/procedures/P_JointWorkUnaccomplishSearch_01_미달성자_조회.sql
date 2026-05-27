





-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-03-22
-- Description: JointWork 미달성자 조회

-- exec P_JointWorkUnaccomplishSearch_01_미달성자_조회 '0000000001','201902','T',''
-- ==================================================
CREATE PROCEDURE [dbo].[P_JointWorkUnaccomplishSearch_01_미달성자_조회]
@점포코드				AS VARCHAR(10)
,@조회년월				AS VARCHAR(6)
,@미달성자체크유무		AS VARCHAR(1)
,@사원코드				AS VARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		--미달성자 조회(미달성자는 jw(j/w1,j/w2,r/p,s/p 4가지) 횟수를 sum한 값이 2회 미만한 자를 의미한다.)
		BEGIN	
			--jw 미달성자 조회쿼리
			IF @미달성자체크유무 = 'T' --jw(j/w1,j/w2,r/p,s/p 4가지) count를 sum한 횟수가 2회 미만한 자
			BEGIN
				SELECT 
					0 AS 선택,pRst.본부, pRst.본부명, pRst.지점, pRst.지점명
					, pRst.멘토사번, pRst.멘토명, pRst.멘티사원코드, pRst.멘티명
					, pRst.조회년월 AS 조회년월
					, ISNULL(pRst.[01],'0') AS 조회년월_JW1횟수	--PIVOT 을 통해 JW구분 값이 01 인 COUNT값 
					, ISNULL(pRst.[02],'0') AS 조회년월_JW2횟수	--PIVOT 을 통해 JW구분 값이 02 인 COUNT값 
					, ISNULL(pRst.[03],'0') AS 조회년월_RP횟수	--PIVOT 을 통해 JW구분 값이 03 인 COUNT값 
					, ISNULL(pRst.[04],'0') AS 조회년월_SP횟수	--PIVOT 을 통해 JW구분 값이 04 인 COUNT값 
					, ISNULL(H.인사변경대상여부,'N') 인사변경대상여부
				FROM 
				(--tmp
						SELECT 
							hu.본부 본부, hu.본부명 본부명, hu.지점 지점, hu.지점명 지점명
							, HU.Mentor사번 멘토사번, hu2.사원명 AS 멘토명 , HU.사원코드 멘티사원코드, hu.사원명 AS 멘티명, ISNULL(LEFT(jw.jw일자,6), @조회년월) AS 조회년월, jw구분
							, CASE 
									--결과(01:신청중,02:승인,03:반려)
									WHEN(isnull(멘토코멘트,'') = ''			and 결과='01') THEN 0
									WHEN(isnull(멘토코멘트,'') <> ''		and 결과='02') THEN 1	--결과가 승인(02)인 경우에만 COUNT
									WHEN(isnull(멘토코멘트,'') <> ''		and 결과='03') THEN 0 
									END sumCount
						FROM 사원마스터V hu
						LEFT OUTER JOIN (
							SELECT 
							* 
							FROM 사원_JointWork
							WHERE LEFT(jw일자,6) = @조회년월	
						) jw
						on hu.사원코드 = jw.멘티사원코드
						INNER JOIN F_ORG_TOPDOWN(@점포코드) GR ON HU.직상점포코드 = GR.점포코드		-- 조직별
						LEFT OUTER JOIN 사원마스터V HU2 ON HU.Mentor사번 = HU2.사원코드				-- hu2.사원명은 mentor 사원명을 의미
						WHERE 
							HU.권한코드 in ('00025','00027','00032') 	--MENTEE(00025),일반(00027),독립(00032)
							AND hu.재직구분 = '001'						--위촉(001), 해촉(002)
							AND ISNULL(HU2.사원코드,'') NOT IN ( '', 'ADMIN', '130001' )		--관리자제외
							AND HU.사원코드 IN (	-- 미달성자count < 2 (미달성자 체크인 경우) 에 해당하는 멘티사원코드 포함체크
												SELECT
													멘티사원코드
												FROM
												(--tmp3
													SELECT
														본부		, 본부명		, 지점		, 지점명	, 멘토사번
														, 멘토명	, 멘티사원코드	, 멘티명	, 조회년월	,결과		,  count(멘티사원코드) AS 미달성자count
													FROM
													(--tmp2
														SELECT 
																hu.본부 본부				, hu.본부명 본부명			, hu.지점 지점
																, hu.지점명 지점명			, HU.Mentor사번 멘토사번	, hu2.사원명 AS 멘토명	
																, HU.사원코드 멘티사원코드	, hu.사원명 AS 멘티명		, ISNULL(LEFT(jw.jw일자,6), @조회년월) AS 조회년월
																, 결과
														FROM 사원마스터V hu
														LEFT OUTER JOIN (
															SELECT 
																* 
															FROM 사원_JointWork
															WHERE LEFT(jw일자,6) = @조회년월	
														) jw
														on hu.사원코드 = jw.멘티사원코드
														INNER JOIN F_ORG_TOPDOWN(@점포코드) GR ON HU.직상점포코드 = GR.점포코드		-- 조직별
														LEFT OUTER JOIN 사원마스터V HU2 ON HU.Mentor사번 = HU2.사원코드				-- hu2.사원명은 mentor 사원명을 의미
														WHERE 
															HU.권한코드 in ('00025','00027','00032') 	--MENTEE(00025),일반(00027),독립(00032)
															AND hu.재직구분 = '001'						--위촉(001), 해촉(002)
															AND ISNULL(HU2.사원코드,'') NOT IN ( '', 'ADMIN', '130001' )		
															AND HU.사원코드 IN (
																SELECT 
																	HU.사원코드 멘티사원코드
																FROM 사원마스터V hu
																LEFT OUTER JOIN (
																	SELECT * FROM 사원_JointWork
																	WHERE LEFT(jw일자,6) = @조회년월
																) jw
																ON hu.사원코드 = jw.멘티사원코드
																INNER JOIN F_ORG_TOPDOWN(@점포코드) GR ON HU.직상점포코드 = GR.점포코드   -- 서울지점거 가져올때.
																LEFT OUTER JOIN 사원마스터V HU2 ON HU.Mentor사번 = HU2.사원코드
																WHERE HU.권한코드 in ('00025','00027','00032') 	--MENTEE(00025),일반(00027),독립(00032)
																AND hu.재직구분 = '001'							--위촉(001), 해촉(002)
																GROUP BY hu.본부, hu.본부명, hu.지점, hu.지점명
																	, HU.Mentor사번, hu2.사원명, HU.사원코드, hu.사원명, LEFT(jw.jw일자,6)
					
															)
													)tmp2
													GROUP BY 본부, 본부명, 지점, 지점명, 멘토사번, 멘토명 , 멘티사원코드, 멘티명, 조회년월, 결과
												)tmp3
												where 미달성자count < 2 --미달성 체크(2회 미만자)
							)--end AND HU.사원코드 IN
				)tmp
				PIVOT (
					SUM(sumCount) FOR jw구분 in ([01],[02],[03],[04])	--jw구분 값 중에 01,02,03,04 을 찾아 sum
				) AS pRst
				LEFT OUTER JOIN 사원_JW_월별미달성자_인사변경반영 H ON pRst.멘티사원코드 = H.사원코드 AND pRst.조회년월 = H.집계년월
				WHERE 멘티사원코드 LIKE ISNULL(@사원코드,'') + '%'
				  AND (ISNULL(pRst.[01],'0') + ISNULL(pRst.[02],'0') + ISNULL(pRst.[03],'0') + ISNULL(pRst.[04],'0')) < 2	--(조회년월_JW1횟수+조회년월_JW2횟수+조회년월_RP횟수+조회년월_SP횟수) SUM한 값이 2 미만인 경우
			
			END --IF END @미달성체크유무 = 'T'																				   
																															  
			IF @미달성자체크유무 = 'F'	--jw(j/w1,j/w2,r/p,s/p 4가지) count를 sum한 횟수 전체								  
			BEGIN
				SELECT 
					0 AS 선택,pRst.본부, pRst.본부명, pRst.지점, pRst.지점명
					, pRst.멘토사번, pRst.멘토명, pRst.멘티사원코드, pRst.멘티명
					, pRst.조회년월 AS 조회년월
					, ISNULL(pRst.[01],'0') AS 조회년월_JW1횟수	--PIVOT 을 통해 JW구분 값이 01 인 COUNT값 
					, ISNULL(pRst.[02],'0') AS 조회년월_JW2횟수	--PIVOT 을 통해 JW구분 값이 02 인 COUNT값 
					, ISNULL(pRst.[03],'0') AS 조회년월_RP횟수	--PIVOT 을 통해 JW구분 값이 03 인 COUNT값 
					, ISNULL(pRst.[04],'0') AS 조회년월_SP횟수	--PIVOT 을 통해 JW구분 값이 04 인 COUNT값 
					, ISNULL(H.인사변경대상여부,'N') 인사변경대상여부
				FROM 
				(--tmp
						SELECT 
							hu.본부 본부, hu.본부명 본부명, hu.지점 지점, hu.지점명 지점명
							, HU.Mentor사번 멘토사번, hu2.사원명 AS 멘토명 , HU.사원코드 멘티사원코드, hu.사원명 AS 멘티명, ISNULL(LEFT(jw.jw일자,6), @조회년월) AS 조회년월, jw구분
							, CASE 
									WHEN(isnull(멘토코멘트,'') = ''			and 결과='01') THEN 0
									WHEN(isnull(멘토코멘트,'') <> ''		and 결과='02') THEN 1	--결과가 승인(02)인 경우에만 COUNT
									WHEN(isnull(멘토코멘트,'') <> ''		and 결과='03') THEN 0 
									END sumCount
						FROM 사원마스터V hu
						LEFT OUTER JOIN (
							SELECT * FROM 사원_JointWork
							WHERE LEFT(jw일자,6) = @조회년월	
						) jw
						on hu.사원코드 = jw.멘티사원코드
						INNER JOIN F_ORG_TOPDOWN(@점포코드) GR ON HU.직상점포코드 = GR.점포코드   -- 조직별
						LEFT OUTER JOIN 사원마스터V HU2 ON HU.Mentor사번 = HU2.사원코드
						WHERE 
							HU.권한코드 in ('00025','00027','00032')						--MENTEE(00025),일반(00027),독립(00032)
							AND hu.재직구분 = '001'											--위촉(001), 해촉(002)
							AND ISNULL(HU2.사원코드,'') NOT IN ( '', 'ADMIN', '130001' )	--관리자 미포함
							AND HU.사원코드 IN (	-- 미달성자count 전체 (미달성자 미체크인 경우) 에 해당하는 멘티사원코드 포함체크
												SELECT
													멘티사원코드
												FROM
												(--tmp3
													SELECT
														본부, 본부명, 지점, 지점명
																, 멘토사번, 멘토명 , 멘티사원코드, 멘티명, 조회년월,결과,  count(멘티사원코드) AS 미달성자count
													FROM
													(--tmp2
														SELECT 
																hu.본부 본부				, hu.본부명 본부명			, hu.지점 지점				, hu.지점명 지점명
																, HU.Mentor사번 멘토사번	, hu2.사원명 AS 멘토명		, HU.사원코드 멘티사원코드	, hu.사원명 AS 멘티명
																, ISNULL(LEFT(jw.jw일자,6)	, @조회년월) AS 조회년월	, 결과
														FROM 사원마스터V hu
														LEFT OUTER JOIN (
															SELECT 
															* 
															FROM 사원_JointWork
															WHERE LEFT(jw일자,6) = @조회년월	
														) jw
														on hu.사원코드 = jw.멘티사원코드
														INNER JOIN F_ORG_TOPDOWN(@점포코드) GR ON HU.직상점포코드 = GR.점포코드		-- 조직별
														LEFT OUTER JOIN 사원마스터V HU2 ON HU.Mentor사번 = HU2.사원코드				-- hu2.사원명은 mentor 사원명을 의미
														WHERE 
															HU.권한코드 in ('00025','00027','00032')						--MENTEE(00025),일반(00027),독립(00032)
															AND hu.재직구분 = '001'											--위촉(001), 해촉(002)
															AND ISNULL(HU2.사원코드,'') NOT IN ( '', 'ADMIN', '130001' )	--관리자 미포함
															AND HU.사원코드 IN (
																SELECT 
																	HU.사원코드 멘티사원코드
																FROM 사원마스터V hu
																LEFT OUTER JOIN (
																	SELECT 
																	* 
																	FROM 사원_JointWork
																	WHERE LEFT(jw일자,6) = @조회년월	
																) jw
																ON hu.사원코드 = jw.멘티사원코드
																INNER JOIN F_ORG_TOPDOWN(@점포코드) GR ON HU.직상점포코드 = GR.점포코드   -- 서울지점거 가져올때.
																LEFT OUTER JOIN 사원마스터V HU2 ON HU.Mentor사번 = HU2.사원코드		-- hu2.사원명은 mentor 사원명을 의미
																WHERE HU.권한코드 in ('00025','00027','00032')						--MENTEE(00025),일반(00027),독립(00032)
																AND hu.재직구분 = '001'												--위촉(001), 해촉(002)
																GROUP BY hu.본부, hu.본부명, hu.지점, hu.지점명, HU.Mentor사번, hu2.사원명, HU.사원코드, hu.사원명, LEFT(jw.jw일자,6)
					
															)
													)tmp2
													GROUP BY 본부, 본부명, 지점, 지점명, 멘토사번, 멘토명 , 멘티사원코드, 멘티명, 조회년월,결과
												)tmp3
												
							)--end AND HU.사원코드 IN
				)tmp
				PIVOT (
					SUM(sumCount) FOR jw구분 in ([01],[02],[03],[04])	--jw구분 값 중에 01,02,03,04 을 찾아 sum
				) AS pRst
				LEFT OUTER JOIN 사원_JW_월별미달성자_인사변경반영 H ON pRst.멘티사원코드 = H.사원코드 AND pRst.조회년월 = H.집계년월
				WHERE 멘티사원코드 LIKE ISNULL(@사원코드,'') + '%'

			END --IF END @미달성체크유무 = 'F'


		END ----JointWork 미달성자 조회------------------//끝

	
    --JointWork 미달성자 조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


