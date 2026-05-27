-- =============================================ㅌ
-- Author:		김정기
-- Create date: 2019.10.22
-- Description:	해촉신청서 등록-- HU229 : 해촉진행상태, 01:지점신청 02:본사승인 03:사업단승인 04:사업단취소 05:본사반려

-- select * From 사원_해촉자관리_상세 where 해촉일련번호 = 56


-- =============================================
CREATE PROCEDURE [dbo].[P_ResignationApplicationPgm_승인_저장_백업_20250228]--					P_ResignationApplicationPgm_저장	
	@구분					VARCHAR(1)		= 'I'		--			''u''	'A'
	, @해촉일련번호			INT				= 0			--			,@P0	,89
	, @사원코드				VARCHAR(10)		= ''		--			,@P1	,N'M010258'
	, @해촉신청일			VARCHAR(8)		= ''		--			,@P2	,N'20200227'
	, @해촉요청일			VARCHAR(8)		= ''		--			,@P3	,N'20200227'
	, @최종해촉일			VARCHAR(8)		= ''		--			,@P4	,NULL
	, @사업단_처리상태		VARCHAR(3)		= ''		--			,@P5 	,N'02'
	, @사업단_승인사원코드	VARCHAR(10)		= ''		--			,@P6	,N''
	, @사업단_승인일자		VARCHAR(8)		= ''		--			,@P7	,N''
	, @사업단_처리사유		VARCHAR(500)	= ''		--					,N'ㅇㅇㅇ'
	, @본사_처리상태		VARCHAR(3)		= ''		--			,@P8 	,NULL
	, @본사_승인사원코드	VARCHAR(10)		= ''		--			,@P9	,NULL
	, @본사_승인일자		VARCHAR(8)		= ''		--			,@P10	,NULL
	, @본사_처리사유		VARCHAR(500)	= ''
	, @해촉서류_파일명		VARCHAR(100)	= ''		--			,@P11	,N'컴퓨터이미지31.PNG'
	, @해촉서류_파일경로	VARCHAR(200)	= ''		--			,@P12	,N'http://121.78.144.56:4050/fsp/FILE/Insa/HaechogPapers/컴퓨터이미지31.PNG'
	, @생보수금사원코드		VARCHAR(10)		= ''		--			,@P13	,N'M050001'
	, @손보수금사원코드		VARCHAR(10)		= ''		--			,@P14	,N'M050001'
	, @해촉구분				VARCHAR(3)		= ''		--			,@P15	,N'01'
	, @해촉상세구분			VARCHAR(3)		= ''		--			,@P16	,N'001'
	, @해촉사유				VARCHAR(500)	= ''		--			,@P17	,N'퇴사사유'
	, @비고					VARCHAR(500)	= ''		--			,@P18	,N'ㅚ사비고'
	, @해촉신청서제출여부	VARCHAR(1)		= ''		--			,@P19	,N'T'
	, @내용증명제출여부		VARCHAR(1)		= ''		--			,@P20	,N'F'
	, @임직원원본여부		VARCHAR(1)		= ''		--			,@P21	,N'F'
	, @화면구분				VARCHAR(10)		= ''		--			,@P22	,NULL
	, @협회생보사			VARCHAR(10)		= ''		--			,@P23	,N'ISR101'
	, @협회생보사자격		VARCHAR(10)		= ''		--			,@P24	,N'02'
	, @협회생보사경력		VARCHAR(2)		= ''		--			,@P25	,N'01'
	, @협회생보사등록일자	VARCHAR(10)		= ''		--			,@P26	,N'20190101'
	, @협회생보사말소일자	VARCHAR(10)		= ''		--			,@P27	,NULL
	, @협회손보사			VARCHAR(10)		= ''		--			,@P28	,N'ISR212'
	, @협회손보사자격  		VARCHAR(10)		= ''		--			,@P29  	,N'01'
	, @협회손보사경력		VARCHAR(2)		= ''		--			,@P30	,N'01'
	, @협회손보사등록일자   VARCHAR(10)		= ''		--			,@P31	,N'20190101'
	, @협회손보사말소일자   VARCHAR(10)		= ''		--			,@P32	,NULL
	, @등록사원코드			VARCHAR(10)		= ''		--			,@P33	,N'admin'
AS
BEGIN

  	SET NOCOUNT ON;

	DECLARE
		@이하사원수					INT = 0
		, @직상점포코드				VARCHAR(10) = ''
		, @권한코드					VARCHAR(10) = ''
		, @일련번호					INT			= 0
		, @사원구분					VARCHAR(3)	= ''
		, @수정전생보수금사원코드	VARCHAR(10)	= ''
		, @수정전손보수금사원코드	VARCHAR(10)	= ''
		, @협회말소일자				VARCHAR(10)	= ''
		, @Emsg						VARCHAR(300)	= ''
		, @협회등록유무				VARCHAR(1)	= ''

	SELECT	 @직상점포코드 = 직상점포코드 
			,@권한코드 = 권한코드
			,@협회등록유무 = 협회등록상태
			,@사원구분 = 사원구분
	FROM	사원마스터V 
	WHERE	사원코드 = @사원코드

	IF ISNULL(@해촉신청일,'') <> '' AND ISDATE(@해촉신청일) <> 1 
	BEGIN
		RAISERROR('퇴사신청일이 날짜형식에 맞지않습니다. [오류]',16, 1, '', '', '')
		RETURN;
	END

	IF ISNULL(@해촉요청일,'') <> '' AND ISDATE(@해촉요청일) <> 1 
	BEGIN
		RAISERROR('퇴사요청일이 날짜형식에 맞지않습니다. [오류]',16, 1, '', '', '')
		RETURN;
	END

	IF ISNULL(@최종해촉일,'') <> '' AND ISDATE(@최종해촉일) <> 1 
	BEGIN
		RAISERROR('최종퇴사일이 날짜형식에 맞지않습니다. [오류]',16, 1, '', '', '')
		RETURN;
	END
	
	IF @구분 = 'A'
	BEGIN

		IF EXISTS ( SELECT	'X' 
					FROM	사원_해촉자관리
					WHERE	해촉일련번호 = @해촉일련번호
					AND		사원코드	 = @사원코드
					AND		사업단_처리상태	 = '02'
					AND		본사_처리상태 <> '01'		-- 20231115 본사 반려 예외 추가
					AND		본사_승인사원코드 <> ''
		)BEGIN
			RAISERROR('사업단에서 승인되었습니다. [수정불가]',16, 1, '', '', '')
			RETURN;
		END

		IF EXISTS ( SELECT	'X' 
					FROM	사원_해촉자관리
					WHERE	해촉일련번호	= @해촉일련번호
					AND		사원코드		= @사원코드
					AND		본사_처리상태	= '02'
		)BEGIN
			RAISERROR('본사에서 승인되었습니다. [수정불가]',16, 1, '', '', '')
			RETURN;
		END

		--if ISNULL(@화면구분,'') <> 'popup'
		--begin
		--
		--
		--END ELSE -- if @화면구분 = 'popup'
		--BEGIN
		IF @사업단_처리상태 <> '01'   -- 사업단 승인처리 => 해촉처리
		BEGIN
			IF @사업단_처리상태 = '02' AND ISNULL(@본사_처리상태,'') = '' -- 사업단 승인처리 => 해촉처리
			BEGIN
				
				if @사원구분 = '001' OR @협회등록유무 = 'Y'
				begin
					IF EXISTS ( SELECT	'X' 
								FROM	사원_해촉자관리
								WHERE	해촉일련번호	= @해촉일련번호
								AND		사원코드		= @사원코드
								AND		ISNULL(해촉서류_파일명,'')	= ''
					)BEGIN
						RAISERROR('승인시 첨부파일은 필수값입니다. [저장불가]',16, 1, '', '', '')
						RETURN;
					END

					IF	ISNULL(@해촉신청서제출여부		,'') = ''
						AND ISNULL(@내용증명제출여부	,'') = ''
						AND ISNULL(@임직원원본여부		,'') = ''
					BEGIN
						RAISERROR('승인시 제출서류 중 1개이상은 필수값입니다. [저장불가]',16, 1, '', '', '')
						RETURN;
					END

					IF EXISTS ( SELECT	'X' 
								FROM	사원_해촉자관리_상세
								WHERE	해촉일련번호	= @해촉일련번호
								AND		해촉사원코드	= @사원코드
								AND		수금이관_계약건수 <> 0
								AND		ISNULL(수금이관대상자_사용인코드,'') = ''
					)BEGIN
						RAISERROR('퇴사자 보험사별 계약목록에 계약건수가 "1" 이상이지만 수금이관대상자 [설계사코드]가 없는 사원이 있습니다. [저장불가]',16, 1, '', '', '')
						RETURN;
					END

					-- 사용인코드 중복체크...
					IF EXISTS (
								SELECT 보험사코드, COUNT(*) 
								FROM 사원_사용인코드
								WHERE 사원코드 = @사원코드
								AND CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN 위촉일자 AND 해촉일자
								GROUP BY 보험사코드 
								HAVING COUNT(*) > 1
					) BEGIN
	
						RAISERROR('동일보험사에 등록된 사용인코드가 2건 이상입니다. 해당사원의 사용인코드를 먼저 정리하세요',16, 1, '', '', '')
						RETURN;	
					END
				END

				/************************************************************************************/
				/***********************1.기초데이터 생성 시작***************************************/
				/************************************************************************************/
				SELECT	A.해촉일련번호
						, A.사원코드 AS 해촉사원코드
						, ISNULL(B.보험사코드,'') AS 보험사코드
						, D.NM_CODE AS 보험사명
						, B.사용인코드
						, B.위촉일자
						, B.해촉일자
						, CASE WHEN ISNULL(A.본사_승인사원코드,'')		<> '' THEN 'Y' ELSE 'N' END AS 본사_승인여부
						, CASE WHEN ISNULL(A.사업단_승인사원코드,'')	<> '' THEN 'Y' ELSE 'N' END AS 사업단_승인여부
						, CONVERT(BIGINT,0) AS 계약건수
						, CASE WHEN LEFT(B.보험사코드,4) = 'ISR1' THEN F.생보협회보험사 ELSE F.손보협회보험사 END AS 협회등록보험사
						, CASE WHEN LEFT(B.보험사코드,4) = 'ISR1' THEN F.생보자격구분 ELSE F.손보자격구분 END AS 협회등록자격
						, E.변액자격
				INTO	#TMP -- drop table #TMP
				FROM	사원_해촉자관리 AS A (NOLOCK)
				LEFT OUTER JOIN 
						사원_사용인코드 AS B (NOLOCK)
				ON		A.사원코드 = B.사원코드
				AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN B.위촉일자 AND B.해촉일자
				--LEFT OUTER JOIN	(
				--					SELECT	A.보험사코드,A.사원코드,MAX(A.위촉일자) AS 위촉일자, MAX(A.해촉일자) AS 해촉일자, MAX(A.사용인코드) AS 사용인코드
				--					FROM	사원_사용인코드 AS A (NOLOCK)
				--					GROUP BY	A.보험사코드,A.사원코드
				--				)AS B ON	A.사원코드 = B.사원코드
				LEFT OUTER JOIN
						SY_HRCODE AS D (NOLOCK)
				ON		B.보험사코드 = D.CD_CODE 
				AND		CL_CODE = 'IS01'
				LEFT OUTER JOIN
						사원마스터V AS E
				ON		A.사원코드 = E.사원코드
				LEFT OUTER JOIN
						사원_상세2 AS F
				ON		A.사원코드 = F.사원코드
				WHERE	A.해촉일련번호 = @해촉일련번호
				ORDER BY D.NO_SORT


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
							AND		(C.계약상태 = 'C01' OR C.계약상태 = 'C07') -- 정상/실효
							GROUP BY A.보험사코드, A.해촉사원코드
				) AS B ON A.해촉사원코드 = B.해촉사원코드 AND A.보험사코드 = B.보험사코드
				
				INSERT INTO 사원_해촉자관리_상세 (
					해촉일련번호
					, 해촉사원코드
					, 보험사코드
					, 수금이관대상자_사원코드
					, 수금이관대상자_사용인코드
					, 수금이관_계약건수
			--		, 전권이관여부
					, 등록일자
					, 등록사원코드
					, 수정일자
					, 수정사원코드
				)	SELECT 
						A.해촉일련번호
					, A.해촉사원코드
					, A.보험사코드
					, B.수금이관대상자_사원코드
					, B.수금이관대상자_사용인코드
					, A.계약건수
					, getDate()
					, @등록사원코드
					, GETDATE()
					, @등록사원코드
					FROM #TMP a
					LEFT OUTER JOIN 
						사원_해촉자관리_상세 b
					ON a.보험사코드 = b.보험사코드
					AND a.해촉일련번호 = b.해촉일련번호
					WHERE b.해촉일련번호 IS NULL


				UPDATE A
				SET		A.수금이관_계약건수 = B.계약건수
				FROM	사원_해촉자관리_상세 AS A 
				INNER JOIN #TMP AS B
				ON A.해촉사원코드 = B.해촉사원코드 AND A.보험사코드 = B.보험사코드


				--삭제후 인서트
				INSERT INTO 사원_해촉자관리_보험사 (
					해촉대상사원코드
					, 해촉대상보험사코드
					, 해촉대상사용인코드
					, 해촉대상사용인위촉일자
					, 해촉대상사용인해촉일자
					, 등록구분
					, 신청일자
					, 보험사수금이관대상자_사원코드
					, 보험사수금이관대상자_사용인코드
					, 보험사수금이관대상자_계약건수
					, 보험사수금이관대상자_전권이관여부
					--, 보험사수금이관대상자_변액자격
					, 해촉예정일
					, 사업단_처리상태
					, 등록사원코드
					, 등록일자
				) 
				SELECT	A.해촉사원코드
						, A.보험사코드
						, E.사용인코드
						, E.위촉일자
						, E.해촉일자
						, '01'	AS 등록구분 -- 01 : 해촉대상자 , 02 : 수기등록
						,CONVERT(VARCHAR(8),GETDATE(),112) AS 신청일자
						, A.수금이관대상자_사원코드
						, A.수금이관대상자_사용인코드
						, A.수금이관_계약건수
						, A.전권이관여부
						--, C.변액자격
						, ''	AS 해촉예정일
						, '01'	AS 사업단_처리상태 -- 01 : 신청
						, @등록사원코드 AS 등록사원코드
						, GETDATE() AS 등록일자
				FROM	사원_해촉자관리_상세 AS A
				--LEFT OUTER JOIN
				--		사원_해촉자관리 AS B
				--ON		A.해촉일련번호 = B.해촉일련번호
				--AND		A.해촉사원코드 = B.사원코드
				LEFT OUTER JOIN
						사원_사용인코드 AS E (NOLOCK)
				ON		A.해촉사원코드 = E.사원코드
				AND		A.보험사코드 = E.보험사코드
				AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN E.위촉일자 AND E.해촉일자
				LEFT OUTER JOIN
						사원마스터 AS C
				ON		A.수금이관대상자_사원코드 = C.사원코드
				WHERE	A.해촉일련번호 = @해촉일련번호
				
				----생보,손보 협회말소 일자중 가장 늦은거 찾기
				--CREATE TABLE #말소일자 (협회일자 VARCHAR(10)) -- DROP TABLE #말소일자
				--
				--INSERT #말소일자
				--SELECT	@협회생보사말소일자
				--UNION ALL
				--SELECT	@협회손보사말소일자
				--
				--SELECT @협회말소일자 = MAX(협회일자) FROM #말소일자
				
				-- 2021.01.04 손혜진 추가, 최종 퇴사일 없이 저장되는 문제가 있어서 추가 함
				if isnull(@최종해촉일,'') = ''
				begin
					RAISERROR('최종퇴사일은 필수 입력 항목 입니다.',16, 1, '', '', '')
					RETURN
				end

				IF @사원구분 = '001' --영업사원
				BEGIN
					UPDATE	A
					SET		퇴직일자	= @최종해촉일
							,재직구분	= '002' -- HU201 : 001 = 영업사원, 002 = 임직원 -- HU202 : 002 = 해촉, 101 = 퇴직
							, 수정일자	= GETDATE()
							, 수정사원코드	= @등록사원코드
					FROM	사원마스터 AS A
					WHERE	사원코드 = @사원코드

					UPDATE	A 
					SET		해촉일자 = @최종해촉일
							, 수정일자	= GETDATE()
							, 수정사원코드	= @등록사원코드
					FROM	사원_사용인코드 AS A
					WHERE	사원코드  = @사원코드
					AND		LEFT(보험사코드,4) = 'ISR1'
					AND		ISNULL(해촉일자,'') IN ('99991231','')

					UPDATE	A 
					SET		해촉일자 = @최종해촉일
							, 수정일자	= GETDATE()
							, 수정사원코드	= @등록사원코드
					FROM	사원_사용인코드 AS A
					WHERE	사원코드  = @사원코드
					AND		LEFT(보험사코드,4) = 'ISR2'
					AND		ISNULL(해촉일자,'') IN ('99991231','')

					UPDATE	A
					SET		최종해촉일	= @최종해촉일
							, 수정일자	= GETDATE()
							, 수정사원코드	= @등록사원코드									
					FROM	사원_해촉자관리 AS A
					WHERE	사원코드 = @사원코드

				END ELSE --@사원구분 = '002' 임직원
				BEGIN
					IF @해촉구분 = '02' -- HU260 : 02 = 임직원퇴사 
					BEGIN
						UPDATE	A
						SET		퇴직일자	= @최종해촉일
								,재직구분	= '101' -- HU201 : 001 = 영업사원, 002 = 임직원 -- HU202 : 002 = 해촉, 101 = 퇴직
								,수정일자	= GETDATE()
								,수정사원코드	= @등록사원코드
						FROM	사원마스터 AS A
						WHERE	사원코드 = @사원코드

						/* 스탭코드가 있는 경우가 있어서 일반 임직원 퇴사에도 사용인코드 해촉처리 로직 삽입 */
						-- 2020 10 21
						UPDATE	A 
						SET		해촉일자 = @최종해촉일
								,수정일자	= GETDATE()
								,수정사원코드	= @등록사원코드
						FROM	사원_사용인코드 AS A
						WHERE	사원코드  = @사원코드
						AND		LEFT(보험사코드,4) = 'ISR1'
						AND		ISNULL(해촉일자,'') IN ('99991231','')

						UPDATE	A 
						SET		해촉일자 = @최종해촉일
								,수정일자	= GETDATE()
								,수정사원코드	= @등록사원코드
						FROM	사원_사용인코드 AS A
						WHERE	사원코드  = @사원코드
						AND		LEFT(보험사코드,4) = 'ISR2'
						AND		ISNULL(해촉일자,'') IN ('99991231','')


					END ELSE IF @해촉구분 = '03' -- 03 = 임직원퇴사+협회말소
					BEGIN
						UPDATE	A
						SET		퇴직일자	= @최종해촉일
								,재직구분	= '101' -- HU201 : 001 = 영업사원, 002 = 임직원 -- HU202 : 002 = 해촉, 101 = 퇴직
								,수정일자	= GETDATE()
								,수정사원코드	= @등록사원코드
						FROM	사원마스터 AS A
						WHERE	사원코드 = @사원코드

						UPDATE	A 
						SET		해촉일자 = @최종해촉일
								,수정일자	= GETDATE()
								,수정사원코드	= @등록사원코드
						FROM	사원_사용인코드 AS A
						WHERE	사원코드  = @사원코드
						AND		LEFT(보험사코드,4) = 'ISR1'
						AND		ISNULL(해촉일자,'') IN ('99991231','')

						UPDATE	A 
						SET		해촉일자 = @최종해촉일
								,수정일자	= GETDATE()
								,수정사원코드	= @등록사원코드
						FROM	사원_사용인코드 AS A
						WHERE	사원코드  = @사원코드
						AND		LEFT(보험사코드,4) = 'ISR2'
						AND		ISNULL(해촉일자,'') IN ('99991231','')
					END ELSE  IF  @해촉구분 = '04'-- 04 = 임직원유자+협회말소
					BEGIN
						UPDATE	A 
						SET		해촉일자 = @최종해촉일
								,수정일자	= GETDATE()
								,수정사원코드	= @등록사원코드
						FROM	사원_사용인코드 AS A
						WHERE	사원코드  = @사원코드
						AND		LEFT(보험사코드,4) = 'ISR1'
						AND		ISNULL(해촉일자,'') IN ('99991231','')

						UPDATE	A 
						SET		해촉일자 = @최종해촉일
								,수정일자	= GETDATE()
								,수정사원코드	= @등록사원코드
						FROM	사원_사용인코드 AS A
						WHERE	사원코드  = @사원코드
						AND		LEFT(보험사코드,4) = 'ISR2'
						AND		ISNULL(해촉일자,'') IN ('99991231','')
					END
				END

                -- 2024.12.03 유정목 추가 : 배은숙 파트장 요청, 해촉 시 로그인 불가 처리
                UPDATE  A
                SET     A.YN_USE = 'F'
                FROM    SY_SYSUSER AS A
                WHERE   A.NO_EMP = @사원코드

				UPDATE	A
				SET		사업단_처리상태			= @사업단_처리상태
						, 사업단_승인사원코드	= @등록사원코드
						, 사업단_승인일자		= CONVERT(VARCHAR(8),GETDATE(),112)
						, 사업단_처리사유		= @사업단_처리사유
						, 해촉신청서제출여부	= @해촉신청서제출여부
						, 내용증명제출여부		= @내용증명제출여부
						, 임직원원본여부		= @임직원원본여부
						, 수정사원코드			= @등록사원코드
						, 수정일자				= GETDATE()
				FROM	사원_해촉자관리 AS A
				WHERE	해촉일련번호 = @해촉일련번호
				AND		사원코드	 = @사원코드
            /* -- 2023-11-17, 논리적버그로 의심됨, 사업단 승인 후 본사승인이 다시 진행되는 경우 사업단승인자정보가 사라짐, 로직존재의미는 ??
			END ELSE
			BEGIN

				UPDATE	A
				SET		사업단_처리상태			= @사업단_처리상태
						, 사업단_승인사원코드	= @등록사원코드
						, 사업단_승인일자		= CONVERT(VARCHAR(8),GETDATE(),112)
						, 사업단_처리사유		= @사업단_처리사유
						, 해촉신청서제출여부	= @해촉신청서제출여부
						, 내용증명제출여부		= @내용증명제출여부
						, 임직원원본여부		= @임직원원본여부
						, 수정사원코드			= @등록사원코드
						, 수정일자				= GETDATE()
				FROM	사원_해촉자관리 AS A
				WHERE	해촉일련번호 = @해촉일련번호
				AND		사원코드	 = @사원코드
            */
			END
		END --END OF @사업단_처리상태 <> '01'


		IF ISNULL(@본사_처리상태,'') <> ''   -- 본사 승인처리 => 해촉처리
		BEGIN
			
			IF @본사_처리상태 = '02'   -- 사원마스터 해촉처리(본사승인시)
			BEGIN

                -- 2024.12.03 유정목 추가 : 배은숙 파트장 요청, 해촉 시 로그인 불가 처리
                UPDATE  A
                SET     A.YN_USE = 'F'
                FROM    SY_SYSUSER AS A
                WHERE   A.NO_EMP = @사원코드

				--최종승인
				UPDATE	A
				SET		본사_처리상태		= @본사_처리상태
						, 본사_승인사원코드	= @등록사원코드
						, 본사_처리사유		= @본사_처리사유
						, 본사_승인일자		= CONVERT(VARCHAR(8),GETDATE(),112)
						, 수정사원코드		= @등록사원코드
						, 수정일자			= GETDATE()
				FROM	사원_해촉자관리 AS A
				WHERE	해촉일련번호 = @해촉일련번호
				AND		사원코드 = @사원코드

				----협회등록정보 변경시
				--UPDATE	A
				--SET		  A.생보협회보험사		= @협회생보사
				--		, A.생보자격구분 		= @협회생보사자격
				--		, A.생보협회경력여부	= @협회생보사경력
				--		, A.생보협회등록일자	= @협회생보사등록일자
				--		, A.생보협회말소일자	= @협회생보사말소일자
				--		, A.손보협회보험사		= @협회손보사
				--		, A.손보자격구분 		= @협회손보사자격  
				--		, A.손보협회경력여부	= @협회손보사경력
				--		, A.손보협회등록일자	= @협회손보사등록일자
				--		, A.손보협회말소일자	= @협회손보사말소일자
				--		, 수정자ID				= @등록사원코드
				--		, 수정일자				= GETDATE()
				--FROM	사원_상세2 AS A
				--WHERE	사원코드 = @사원코드

				--UPDATE	A
				--SET		최종해촉일				= @최종해촉일
				--		, 수정사원코드			= @등록사원코드
				--		, 수정일자				= GETDATE()
				--FROM	사원_해촉자관리 AS A
				--WHERE	해촉일련번호 = @해촉일련번호
				--AND		사원코드	 = @사원코드


			END else -- 본사승인 아니고 본사반려시
			begin
				--최종승인
				UPDATE	A
				SET		본사_처리상태		= @본사_처리상태
						, 본사_승인사원코드	= @등록사원코드
						, 본사_처리사유		= @본사_처리사유
						, 본사_승인일자		= CONVERT(VARCHAR(8),GETDATE(),112)
						, 수정사원코드		= @등록사원코드
						, 수정일자			= GETDATE()
				FROM	사원_해촉자관리 AS A
				WHERE	해촉일련번호 = @해촉일련번호
				AND		사원코드 = @사원코드
			end
		END
	END -- @구분 = 'A' OF END


END
