

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-23>
-- Description:	<Description,,>
-- SELECT * from 사원_제재이력관리  사원_생손보협회등록말소이력 delete from 사원_제재이력관리
-- exec P_FP제재이력_조회 '', 'H01', '','','0000000001' select 위촉일자,* from 사원마스터v where 사원명 = '김진아' or 사원코드 = 'admin'
-- update 사원_제재이력관리 set 상위MGR상이 = 'Y' where 사원코드 = '150930' or 사원코드 = 'admin'
--insert into 사원_제재이력관리(접수일자, 사원코드, 세부사항, 제재양정, 위반세부) values ('20190121', '150930', '테스트데이터입니다.', '02', '02')
-- =============================================
CREATE PROCEDURE [dbo].[P_FP제재이력_저장] 
@저장타입				AS VARCHAR(2)	= ''
, @접수일자				AS VARCHAR(8)	= ''
, @사원코드				AS VARCHAR(10)	= ''
, @일련번호				AS BIGINT		= 0
, @원심_일련번호		AS INT		= ''
, @제재양정항목			AS VARCHAR(2)	= ''
, @정지시작일			AS VARCHAR(8)	= ''
, @정지종료일			AS VARCHAR(8)	= ''
, @영윤위제재양정항목	AS VARCHAR(2)	= ''
, @위반세부				AS VARCHAR(2)	= ''
, @비고					AS VARCHAR(300) = ''
, @구분					AS VARCHAR(2)	= ''
, @조항					AS VARCHAR(20)	= ''
, @위반기간시작일		AS VARCHAR(8)	= ''
, @위반기간종료일		AS VARCHAR(8)	= ''
, @세부사항				AS VARCHAR(200)	= ''
, @증권번호				AS VARCHAR(100)	= ''
, @상위MGR상이			AS VARCHAR(1)	= ''
, @경감여부				AS VARCHAR(1)	= ''
, @LMS통지				AS VARCHAR(1)	= ''
, @제재확정일			AS VARCHAR(8)	= ''
, @조치일자				AS VARCHAR(8)	= ''
, @위원회개최일			AS VARCHAR(8)	= ''
, @제재시효만료일		AS VARCHAR(8)	=	''
, @제재점수				AS INT			= ''
, @재심의여부			AS VARCHAR(1)	=	''
, @마스터Mentor			AS VARCHAR(10)	= ''
, @마스터MP				AS VARCHAR(10)	= ''
, @마스터EP				AS VARCHAR(10)	= ''
, @제재기관구분			AS VARCHAR(2)	= ''
, @제재기관코드			AS VARCHAR(10) = ''
, @귀속영윤위월			AS VARCHAR(6) = ''
, @최종여부				AS VARCHAR(1) = ''
, @금융사고여부			AS VARCHAR(1) = ''
								
, @등록수정사번			AS VARCHAR(10)	  =	''


AS
BEGIN
	
	SET NOCOUNT ON

     IF @저장타입 = 'iu'
		BEGIN
			IF NOT EXISTS	(
									SELECT	1
									FROM	사원_제재이력관리
									WHERE	일련번호 = @일련번호
							)

					BEGIN

						INSERT INTO	사원_제재이력관리(	
									사원코드
									, 원심_일련번호
									, 접수일자

									, 제재양정항목
									, 정지시작일
									, 정지종료일
									, 영윤위제재양정항목		
									, 위반세부
									, 비고
									, 구분
									, 조항	
									, 위반기간시작일
									, 위반기간종료일		
									, 세부사항		
									, 증권번호		
									, 상위MGR상이
									, 경감여부
									, LMS통지		
									, 제재확정일	
									, 조치일자		
									, 위원회개최일	
									, 제재시효만료일
									, 제재점수		
									, 재심의여부
									, Mentor
									, MP
									, EP
									, 제재기관구분
									, 제재기관코드
									, 귀속영윤위월
									, 최종여부
									, 금융사고여부

									, 등록사원코드
									, 등록일자
									, 수정사원코드
									, 수정일자
									) 
							VALUES (
									@사원코드
									, @원심_일련번호
									, @접수일자

									, @제재양정항목
									, @정지시작일
									, @정지종료일
									, @영윤위제재양정항목
									, @위반세부
									, @비고
									, @구분
									, @조항	
									, @위반기간시작일
									, @위반기간종료일
									, @세부사항		
									, @증권번호		
									, ISNULL(@상위MGR상이,'')
									, @경감여부
									, @LMS통지
									, @제재확정일	
									, @조치일자		
									, @위원회개최일	
									, @제재시효만료일
									, @제재점수		
									, @재심의여부
									, @마스터Mentor
									, @마스터MP
									, @마스터EP
									, @제재기관구분
									, @제재기관코드
									, @귀속영윤위월
									, @최종여부
									, @금융사고여부
									
									, @등록수정사번
									, GETDATE()
									, @등록수정사번
									, GETDATE()
									)
						

						DECLARE @임시일련번호 INT
						SET @임시일련번호 = SCOPE_IDENTITY() --자동증가되는 항목을 가져온다.

						UPDATE	사원_제재이력관리						   --일련번호배정
						SET		원심_일련번호 = @임시일련번호
						WHERE	구분 = '01' 
						AND		일련번호 = @임시일련번호


						UPDATE	사원_제재이력관리
						SET		Mentor	= CASE WHEN C.구분 = 'MT' THEN C.사원코드 ELSE A.Mentor END
						,		MP		= CASE WHEN C.구분 = 'MP' THEN C.사원코드 ELSE A.MP END
						,		EP		= CASE WHEN C.구분 = 'EP' THEN C.사원코드 ELSE A.EP END
						FROM	사원_제재이력관리 A
						INNER JOIN 사원점포변경이력 B ON A.사원코드 = B.사원코드
						INNER JOIN 사원마스터V M ON M.사원코드 = B.사원코드
						INNER JOIN 점포_수수료지사장이력 C ON B.직상점포코드 = C.점포코드

						WHERE B.일련번호 = @임시일련번호
						AND LEFT(A.위반기간시작일,6) BETWEEN B.시작년월 AND B.종료년월
						AND B.종료년월 <> '999912'

					END --insert문끝
						

					 ELSE
						BEGIN
							UPDATE	사원_제재이력관리

							SET		위반기간시작일		= @위반기간시작일
							,		위반기간종료일		= @위반기간종료일
							,		제재확정일			= @제재확정일
							,		조치일자			= @조치일자
							,		위원회개최일		= @위원회개최일
							,		제재시효만료일		= @제재시효만료일
							,		제재양정항목		= @제재양정항목
							,		정지시작일			= @정지시작일
							,		정지종료일			= @정지종료일
							,		접수일자			= @접수일자

							,		영윤위제재양정항목	= @영윤위제재양정항목
							,		위반세부			= @위반세부
							,		비고				= @비고
							,		조항				= @조항
							,		구분				= @구분
							,		세부사항			= @세부사항
							,		증권번호			= @증권번호
							,		상위MGR상이			= ISNULL(@상위MGR상이,'')
							,		LMS통지				= @LMS통지
							,		제재점수			= @제재점수
							,		재심의여부			= @재심의여부

							,		제재기관구분		= @제재기관구분
							,		제재기관코드		= @제재기관코드
							,		귀속영윤위월		= @귀속영윤위월
							,		최종여부			= @최종여부
							,		금융사고여부		= @금융사고여부

							,		수정사원코드		= @등록수정사번
							,		수정일자			= GETDATE()
			
							WHERE	일련번호			= @일련번호
						END
		END

	IF @저장타입 = 'd'
		BEGIN
			DELETE FROM 사원_제재이력관리
			WHERE		일련번호		= @일련번호
		END
END
