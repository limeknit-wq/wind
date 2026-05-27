
 /*
   사업소득신고 출력 이력
   made by IC,Kim
   2017.12.23
 */
 CREATE proc P_Pay_사업소득신고출력이력
	 @구분        varchar(1)  = 's',
	 @사원코드    varchar(10) = '',
	 @귀속년도    varchar(4)  = '',
	 @시작년월    varchar(6)  = '',
	 @종료년월    varchar(6)  = '',
	 @점포코드    varchar(10) = '',
	 @작업사원    varchar(10) = ''
 as 
    set nocount on;

	
	if @구분 = 'i'
		insert into Pay_사업소득신고출력이력(작업일자, 사원코드, 작업사원, 귀속년도, 시작년월, 종료년월)
		select convert(varchar(8),getdate(),112), @사원코드, @작업사원, @귀속년도, @시작년월, @종료년월 

    if @구분 = 's'
	    select a.작업일자, a.귀속년도, a.시작년월, a.종료년월, b.사원명, b.직책, b.본부명, b.지사명, b.지점명,b.팀명, 
		       c.사원명 as 작업사원명 
		  from Pay_사업소득신고출력이력 a  
		  inner join 사원마스터v b on a.사원코드 = b.사원코드
		  inner join F_ORG_TopDown(@점포코드) og on b.직상점포코드 = og.점포코드 
		  left outer join 사원마스터v c on a.작업사원 = c.사원코드 
		where a.작업일자 between @시작년월 and @종료년월  