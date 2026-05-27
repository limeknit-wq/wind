 
/*
  DB이관용 프로그램
  made by IC,Kim

  
 select * from tmp_이관테이블_컬럼정리_신 

*/

CREATE proc [dbo].[P_TableMoveList_detail_등록수정]

  @일련번호           AS BIGINT = 0 
, @신테이블아이디     AS VARCHAR(100)='' 
, @컬럼명             AS VARCHAR(100)=''
, @컬럼타입           AS VARCHAR(50)=''
, @컬럼설명           AS VARCHAR(300)=''
, @구분               AS VARCHAR(10)=''
, @구_매칭컬럼        as varchar(100)=''
, @검증방법           AS VARCHAR(50)=''
, @합계               AS NUMERIC(18, 0)=0
, @비고               AS VARCHAR(100)=''
, @수정사원코드       as varchar(10)=''

as
  set nocount on;
  
  -- 기본자료 업데이트
  update a 
   set  
      신테이블아이디 = @신테이블아이디 
	, 컬럼명 = @컬럼명
	, 컬럼타입 = @컬럼타입
	, 컬럼설명 = @컬럼설명
	, 구분 = @구분
	, 구_매칭컬럼 = @구_매칭컬럼
	, 검증방법 = @검증방법
	, 합계 = @합계
	, 비고 = @비고
	, 수정사원코드 = @수정사원코드
	, 수정일자 = getdate()
  from tmp_이관테이블_컬럼정리_신 a
 where  일련번호 = @일련번호

 -- 매칭된 컬럼 타입 처리...
  update a set 구_컬럼타입 = b.컬럼타입 
  from tmp_이관테이블_컬럼정리_신 a
     inner join tmp_이관테이블_컬럼정리_구 b on a.이관테이블일련번호 = b.이관테이블일련번호 and a.구_매칭컬럼 = b.컬럼명 
	 and a.이관테이블일련번호 = @일련번호

