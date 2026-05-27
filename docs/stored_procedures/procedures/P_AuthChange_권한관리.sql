
/*
  - 권한관리 
  - IC,Kim 
  - 2016.07.15
*/

-- P_AuthChange_권한관리 's1'
CREATE proc [dbo].[P_AuthChange_권한관리]
@구분           varchar(2)  ='i',
@권한코드       varchar(10) = '',
@권한명         varchar(50) = '',
@권한분류       varchar(10) = '',
@사용여부       varchar(1)  = '',
@등록사원       varchar(10) = '',
@회사구분       varchar(30) = ''
as
 begin

  set nocount on;

   if @구분 = 's1'

    --SELECT '' 권한코드,':: 전체 ::' 권한명, '' 권한분류,'' 조직권한, '' 조직권한레벨, '' 사용여부, '' 게시판권한사용여부 , '' 회사구분
	-- UNION ALL
	SELECT * FROM SY_권한관리V order by 순서
	-- WHERE	회사구분 like isnull(@회사구분,'') + '%'

   ELSE if @구분 = 's2'

   -- SELECT '' 권한분류, ':: 전체 ::' 조직권한, '' 조직권한레벨 ,'' 회사구분
	--UNION ALL
	select distinct 권한분류,조직권한,조직권한레벨  from SY_권한관리V 
	
   -- if @구분 = 'i'  -- 신규등록..	 

   ELSE IF @구분 = 's3'  --- 게시판에서 사용....
   BEGIN
     if @권한분류 = '00' -- 회사전체권한이면...권한대상자 모두 보이게...
			SELECT '' 권한코드,':: 전체 ::' 권한명, '' 권한분류,'' 조직권한, '' 조직권한레벨, '' 사용여부, '' 게시판권한사용여부, '' 회사구분 , 0 순서, '' 구분1, 0 구분1_순서, '' 구분2, 0 구분2_순서
			UNION ALL
			SELECT * FROM SY_권한관리V 
			WHERE	게시판권한사용여부 = 'T'
			  and 권한코드 not in ('00002')  -- admin 제외.
     else 
	      	SELECT '' 권한코드,':: 전체 ::' 권한명, '' 권한분류,'' 조직권한, '' 조직권한레벨, '' 사용여부, '' 게시판권한사용여부, '' 회사구분, 0 순서, '' 구분1, 0 구분1_순서, '' 구분2, 0 구분2_순서
			UNION ALL
			SELECT * FROM SY_권한관리V 
			WHERE	권한분류 <> '00'
			AND		게시판권한사용여부 = 'T'
			and 권한코드 not in ('00002')  -- admin 제외.
   END

   ELSE IF @구분 = 'J1'
   BEGIN
	SELECT '' 권한코드,':: 전체 ::' 권한명, '' 권한분류,'' 조직권한, '' 조직권한레벨, '' 사용여부, '' 게시판권한사용여부, '' 회사구분
	UNION ALL
	SELECT 권한코드, 권한조회명칭, '' 권한분류, '' 조직권한, '' 조직권한레벨, '' 사용여부, '' 게시판권한사용여부, '' 회사구분 FROM SY_권한관리 
	WHERE	권한분류 <> '00'
	AND		 사용여부 = 'T'
   END
  
   else if @구분 = 'J2' begin  -- 후보자/위촉자 등록시 기본 직책 셋팅...
   
    SELECT * FROM SY_권한관리V  
	  where 구분1 = 'T'
	    order by 구분1_순서

   end  


  -- EXEC  P_AuthChange_권한관리 's3','','','04','',''

  /*SELECT * 
  FROM SY_권한관리V
  WHERE	CONVERT(INT,권한분류) >= CONVERT(INT,'04')*/
 end
