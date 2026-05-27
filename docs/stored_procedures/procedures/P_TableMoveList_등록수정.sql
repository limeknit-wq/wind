/*
  DB이관용 프로그램
  made by IC,Kim
*/

CREATE proc [dbo].[P_TableMoveList_등록수정]

 @일련번호        AS INT = 0
, @구테이블명     AS VARCHAR(50)=''
, @구테이블아이디 AS VARCHAR(50)=''
, @작업구분       AS VARCHAR(50)=''
, @이관일자       AS VARCHAR(50)=''
, @대상여부       AS VARCHAR(50)=''
, @신테이블명     AS VARCHAR(50)=''
, @신테이블아이디 AS VARCHAR(50)=''
, @디비명         AS VARCHAR(20)=''
, @자동계산       AS VARCHAR(1)=''
, @스크립트작성   AS VARCHAR(50)=''
, @클리어         AS VARCHAR(50)=''
, @테이블없음     AS VARCHAR(10)=''
, @필드오류       AS VARCHAR(10)=''
, @기존_변경      AS VARCHAR(10)=''
, @처리완료       AS VARCHAR(1)=''
, @원본건수       AS NUMERIC(18, 0)=0
, @이관건수       AS NUMERIC(18, 0)=0
, @비고           AS VARCHAR(300)=''
, @필드자동추출   AS VARCHAR(1) ='' 
, @업무구분       as varchar(50) =''
, @건수미매칭     as varchar(1) =''
, @수정사원코드   as varchar(10)=''

as
  set nocount on;
  
  update a 
   set 
       구테이블명		= @구테이블명
     , 구테이블아이디	= @구테이블아이디
     , 작업구분			= @작업구분
     , 이관일자			= @이관일자
     , 대상여부			= @대상여부
     , 신테이블명		= @신테이블명
     , 신테이블아이디	= @신테이블아이디
     , 디비명			= @디비명
     , 자동계산			= @자동계산
     , 스크립트작성		= @스크립트작성
     , 클리어			= @클리어
     , 테이블없음		= @테이블없음
     , 필드오류			= @필드오류
     , 기존_변경		= @기존_변경
     , 처리완료			= @처리완료
	 , 건수미매칭       = @건수미매칭
     , 원본건수			= @원본건수
     , 이관건수			= @이관건수
     , 비고				= @비고
     , 필드자동추출		= @필드자동추출
	 , 업무구분         = @업무구분 
     , 최종수정일자		= getdate()
	 , 수정사원코드     = @수정사원코드 
  from tmp_이관작업정리 a
 where  일련번호 = @일련번호




