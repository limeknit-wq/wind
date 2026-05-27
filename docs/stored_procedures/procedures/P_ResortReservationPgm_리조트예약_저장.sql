-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.08
-- Description:	리조트(콘도)예약 신청
-- =============================================
CREATE PROCEDURE [dbo].[P_ResortReservationPgm_리조트예약_저장]
@MOD				AS NVARCHAR(2)
, @일련번호			AS BIGINT
, @사원코드			AS NVARCHAR(10)
, @연락처			AS NVARCHAR(15)
, @콘도명			AS NVARCHAR(10)
, @평수				AS NVARCHAR(10)
, @객실수			AS SMALLINT
, @몇박				AS SMALLINT
, @몇일				AS SMALLINT
, @예약신청일		AS NVARCHAR(8)
, @예약희망1_시작일 AS NVARCHAR(8)
, @예약희망1_종료일 AS NVARCHAR(8)
, @예약희망2_시작일 AS NVARCHAR(8)
, @예약희망2_종료일 AS NVARCHAR(8)
, @항공권예약여부	AS NVARCHAR(10)
, @진행상황			AS NVARCHAR(10)
, @예약취소요청		AS NVARCHAR(10)
, @비고				AS NVARCHAR(1000)

, @등록수정사번		AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;


	IF @MOD = 'IU'
		BEGIN
			   IF NOT EXISTS	(
									SELECT	1
									FROM	사원_리조트예약신청
									WHERE	일련번호 = @일련번호
									)
			
						INSERT INTO	사원_리조트예약신청( 
										  사원코드
										, 연락처
										, 콘도명
										, 평수
										, 객실수
										, 몇박
										, 몇일
										, 예약신청일
										, 예약희망1_시작일
										, 예약희망1_종료일
										, 예약희망2_시작일
										, 예약희망2_종료일
										, 항공권예약여부
										, 진행상황
										, 예약취소요청
										, 비고
										
										, 등록사원코드
										, 등록일자
										, 수정사원코드
										, 수정일자
									) 
			
							VALUES ( 		
										  @사원코드
										, @연락처
										, @콘도명
										, @평수
										, @객실수
										, @몇박
										, @몇일
										, @예약신청일
										, @예약희망1_시작일
										, @예약희망1_종료일
										, @예약희망2_시작일
										, @예약희망2_종료일
										, @항공권예약여부
										, @진행상황
										, isnull(@예약취소요청,'')
										, @비고
			
										, @등록수정사번
										, GETDATE()
										, @등록수정사번
										, GETDATE()
									)
				
					 ELSE
						UPDATE	사원_리조트예약신청
						SET		  연락처			= @연락처
								, 콘도명			= @콘도명
								, 평수				= @평수
								, 객실수			= @객실수
								, 몇박				= @몇박
								, 몇일				= @몇일
								, 예약희망1_시작일	= @예약희망1_시작일
								, 예약희망1_종료일	= @예약희망1_종료일
								, 항공권예약여부	= @항공권예약여부
								, 진행상황			= @진행상황
								, 예약취소요청		= @예약취소요청
								, 비고				= @비고

								, 수정사원코드		= @등록수정사번
								, 수정일자			= GETDATE()
			
						WHERE	일련번호 = @일련번호
		END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM 사원_리조트예약신청
			WHERE		일련번호	= @일련번호
		END
   


END

