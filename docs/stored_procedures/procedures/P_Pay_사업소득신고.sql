/* 
   사업소득신고 생성 및 조회
   ic,Kim
   2017.10.20

*/
 
/*
-- drop table Pay_사업소득신고
 create table Pay_사업소득신고(
    업적년월      varchar(8) not null,
	사원코드      varchar(10) not null,
	본부          varchar(10) null,
	지사          varchar(10) null, 
	지점          varchar(10) null,
	주민번호      varchar(20) null,
	소득액        numeric(18,0) default 0 ,
	소득세        numeric(18,0) default 0 ,
	지방소득세    numeric(18,0) default 0 , 
	차인지급액    numeric(18,0) default 0 ,

	등록사원코드  varchar(10) not null,
	등록일자      datetime not null default getdate(),
	수정사원코드  varchar(10) not null,
	수정일자      datetime not null default getdate(),
	primary key(업적년월,사원코드)
	)
*/
 
 -- P_Pay_사업소득신고 'B','201708','0000000001','ADMIN'
 -- P_Pay_사업소득신고 'S','201708','0000000001','ADMIN'
 -- P_Pay_사업소득신고 'S','201801','0000000007','ADMIN','고명숙',''
 -- select * from Pay_사업소득신고
CREATE PROCEDURE [dbo].[P_Pay_사업소득신고](
	@구분			varchar(2)	= 'S'
	, @업적년월_시작		varchar(6)	= ''
	, @업적년월_종료		varchar(6)	= ''
	, @점포코드		varchar(10)	= ''
	, @등록사원코드	varchar(10)	= ''
	, @사원명		varchar(50)	= ''
	, @직책코드		varchar(50)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
  
	declare @MSG varchar(100);

	select @사원명		= isnull(@사원명, '')
	select @직책코드	= isnull(@직책코드, '')
    /*
	if @구분 = 'B' -- 사업소득 생성.  -----------------------------------------------------------------------------------------------------
	begin

	    -- 사업소득신고 마감 체크
	    if exists(select 1 from 마감마스터 where 업적년월 =@업적년월 and 사업소득신고마감 = 'T')
		begin
			select @MSG = '[' + @업적년월 +  '] 해당월의 사업소득신고가 마감되었습니다. !! ';

			RAISERROR(@MSG, 16, -1)
			RETURN
		end
		-- 계좌이체 자료생성 체크..
		if not exists(select 1 from Pay_수수료계좌이체 where 업적년월 =@업적년월)
		begin
			select @MSG = '[' + @업적년월 +  '] 해당월의 계좌이체 자료생성이 되지 않았습니다. !! ';

			RAISERROR(@MSG, 16, -1)
			RETURN
		end

		-- 집계용임시테이블   
		-- drop table #tmp_Pay_사업소득신고
		create table #tmp_Pay_사업소득신고(
			업적년월	varchar(8)		NOT NULL
			, 사원코드	varchar(10)		NOT NULL
			, 소득액	numeric(18, 0)	NULL		DEFAULT 0
		)
		
		insert into #tmp_Pay_사업소득신고(업적년월, 사원코드, 소득액)
		-- 수수료에서 가져오기
		select	a.업적년월, a.사원코드, a.세전지급액 + a.기타지급세전물품 as 소득액
		from	수수료집계_사원v as a (nolock)
				left outer join Pay_수수료계좌이체 as c (nolock)		--소득이 없어도 신고는 들어가야 함
				on a.업적년월 = c.업적년월
				and a.사원코드 = c.사원코드
				and c.본사보류 not in ('1')
		where	a.업적년월 = @업적년월
		and		a.세전지급액 + a.기타지급세전물품 > 0		--a.실지급액 > 0
         
		union 

		-- 시책에서 가져오기
		select	업적년월, 사원코드, 합계
		from	Pay_예외처리_시책 (nolock)
		where	업적년월	= @업적년월
		and		실지급액	> 0

		-- 해당 업적년의 사업소득신고 내역 삭제
		delete from Pay_사업소득신고 where 업적년월 = @업적년월
			
		select	사원코드, sum(a.소득액) as 소득액
				, 소득세 = FLOOR(sum(a.소득액) * 1.0 * 3 / 1000) * 10
				, 주민세 = FLOOR(sum(a.소득액) * 1.0 * 3 / 10000) * 10
		into	#RST
		from	#tmp_Pay_사업소득신고 as a
		group by 사원코드

		update	a
		set		소득세	= 0
		,		주민세	= 0
		from	#RST as a
		where	소득세	< 1000

		-- 최종 사업소득결과 등록
		insert into Pay_사업소득신고(업적년월, 사원코드, 본부, 지사, 지점, 주민번호
				, 소득액, 소득세, 지방소득세, 차인지급액, 등록사원코드, 수정사원코드)
		select	@업적년월 업적년월, a.사원코드, b.본부,  b.지사, b.지점, b.주민번호
				, a.소득액, a.소득세, a.주민세 as 지방소득세, (a.소득액 - a.소득세 - a.주민세) as 차인지급액, 'ADMIN', 'ADMIN'
		from	#RST as a
				inner join 사원마스터_시점별V as b (nolock)
				on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
	end
	*/
	if @구분 = 'S'
	begin
		-- 사업소득신고조회	
		select	일련번호, 지급년월, a.사원코드 ,지급년월일, 소득자명, 내외국인, a.주민번호 , '940906' 소득구분, '보험설계' 소득구분2, a.사원코드 코드
		        , a.세율, a.소득액, a.소득세, 지방소득세, 차인지급액
		 -- d.본부명, d.지사명, d.지점명, a.사원코드, b.사원명, replace(b.주민번호,'-','') 주민번호, b.직책, a.소득액, a.소득세, a.지방소득세, 차인지급액	 
		from	Pay_사업소득신고 as a (nolock)
				--inner join 사원마스터v as b (nolock)
				--on a.사원코드 = b.사원코드 --and @업적년월 between b.시작년월 and b.종료년월
				--수정:사원의 조직변경이력만 보고, 조직의 시작일은 제외
				--inner join F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) as d
				--on b.직상점포코드 = d.점포코드
				inner join 사원마스터V b (nolock) on a.사원코드 = b.사원코드 --and @업적년월 between b.시작년월 and b.종료년월
				inner join F_ORG_TopDown(@점포코드) d on b.직상점포코드 = d.점포코드
		where	지급년월	between @업적년월_시작 and @업적년월_종료
		and		b.사원명	like @사원명 + '%'
		and		b.직책코드	like @직책코드 + '%'
		order by d.순서3 , b.사원명
	end
END