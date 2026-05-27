/*
 - 수입수수료 업로드 테이블에, 항목필드 추가..
 - 2016.03.05
 - ic,kim

exec P_PayUpload_테이블항목추가 'RAW_동부화재_일반','테스트1','숫자'
drop proc P_PayUpload_테이블항목추가

select * from RAW_동부화재_일반

*/
CREATE proc [dbo].[P_PayUpload_테이블항목추가] 
	 @테이블명   nvarchar(100) = '',
	 @항목명     nvarchar(50) = '',
	 @항목타입   nvarchar(50) = ''
as
set nocount on

-- 소속점포, 관리자사번 업데이트
declare @본문 varchar(2000) , @프로시져명 varchar(50)=''

--@항목명 : 계약상세정보, 증권번호, 회차  -> 공통 칼럼이므로 [삭제/추가] 불가!
IF @항목명 IN ('계약상세정보','증권번호','회차',
               '점포코드','계약구분정보',
               '계약관리자',  '계약관리자명', '계약관리자점포명',
               '모집사원코드','모집사원명','모집사원점포코드','모집사원점포명',
			   '수금사원코드','수금사원명','수금사원점포코드','수금사원점포명')
BEGIN
	RAISERROR('[증권번호,회차,계약상세(구분)정보,점포코드,계약관리자(명),모집사원코드(명),수금사원코드(명)] 칼럼은 공통 칼럼이므로 [삭제/추가] 불가',16,-1);
	RETURN
END

if(@항목타입 = 'DEL') begin
   set @본문 = ' alter table '+@테이블명+' drop column '+@항목명 
end
else begin
 
	 set @본문 = ' alter table '+@테이블명+' add '+@항목명 
 
	 if (@항목타입 ='문자10')
		set @본문 = @본문 +' nvarchar(10) null ' 
	 if (@항목타입 ='문자50')
		set @본문 = @본문 +' nvarchar(50) null ' 
	 if (@항목타입 ='문자100')
		set @본문 = @본문 +' nvarchar(100) null ' 
	 if (@항목타입 ='문자200')
		set @본문 = @본문 +' nvarchar(200) null ' 

	 if (@항목타입 ='숫자')
		set @본문 = @본문 +' numeric(18,0) null ' 
	 if (@항목타입 ='소수')
		set @본문 = @본문 +' numeric(10,4) null ' 
	 if (@항목타입 = '날짜')
		set @본문 = @본문 +' nvarchar(10) null ' 
 end

exec(@본문)

-- 업로드 프로시져도 새로 생성해준다.
set @프로시져명 = 'P_'+@테이블명

exec P_PayUpload_보험사별업로드_프로시저생성 @프로시져명
  
	 
