

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-23>
-- Description:	<Description,,>
-- SELECT * from 사원_제재이력관리  사원_생손보협회등록말소이력 delete from 사원_제재이력관리
-- exec P_FP제재이력_조회 '', 'H01', '','','0000000001' select 위촉일자,* from 사원마스터v where 사원명 = '김진아' or 사원코드 = 'admin'
-- update 사원_제재이력관리 set 상위MGR상이 = 'Y' where 사원코드 = '150930' or 사원코드 = 'admin'
--insert into 사원_제재이력관리(접수일자, 사원코드, 세부사항, 제재양정, 위반세부) values ('20190121', '150930', '테스트데이터입니다.', '02', '02')
-- =============================================
CREATE PROCEDURE [dbo].[P_FPSanctionsHis_누적제재점수_제재처리_저장] 
@저장타입				AS VARCHAR(2)	= ''
, @일련번호				AS INT
, @처분일자				AS VARCHAR(8) = ''
, @처분결과				AS VARCHAR(2) = ''
, @사원코드				AS VARCHAR(10) = ''
, @비고					AS VARCHAR(300)=''
, @등록수정사번			AS VARCHAR(10) = ''


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	 
     IF @저장타입 = 'iu'
		BEGIN
			IF NOT EXISTS	(
									SELECT	1
									FROM	사원_제재이력_관리자처분이력
									WHERE	일련번호 = @일련번호
							)

					BEGIN
						INSERT INTO	사원_제재이력_관리자처분이력(	
										사원코드
										, 처분일자
										, 처분결과
								--		, 최종집계일자
										, 비고

										, 등록사원코드
										, 등록일자
										, 수정사원코드
										, 수정일자
									) 
			
							VALUES (
										@사원코드
										, @처분일자
										, @처분결과
										, @비고

										, @등록수정사번
										, GETDATE()
										, @등록수정사번
										, GETDATE()
									)

					
					END
			
						

					 ELSE
						BEGIN
							UPDATE	사원_제재이력_관리자처분이력

							SET		처분일자			= @처분일자
							,		처분결과			= @처분결과
							,		비고				= @비고

							,		수정사원코드		= @등록수정사번
							,		수정일자			= GETDATE()
			
							WHERE	일련번호			= @일련번호
						END
		END

	IF @저장타입 = 'd'
		BEGIN
			DELETE FROM 사원_제재이력_관리자처분이력
			WHERE		일련번호		= @일련번호
		END
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
