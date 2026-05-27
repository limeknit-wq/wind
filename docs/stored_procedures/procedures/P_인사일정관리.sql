
/*
  - 인사일정관리
  - 2020.02.07
  - JY,Choi
 exec P_SY_일정관리 'ADMIN','20180417','1200',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'20180417','s',''

  - 2016.10.18
  - S.H.J
  - 색상 컬럼 추가

*/
CREATE proc [dbo].[P_인사일정관리]
@사원번호 nvarchar(10) = '' ,
@시작일자 nvarchar(8) = '',
@시작시간 nvarchar(4) = '',
@종료일자 nvarchar(8) = '',
@종료시간 nvarchar(4) = '',
@일정제목 ntext = '',
@일정내용 ntext = '',
@일정순서 int = 0,
@종일여부 int = 0,
@순서여부 int = 0,
@일련번호 bigint = 0,
@조회날짜 nvarchar(8),
@GBN      varchar(1) ='',
@색상	  NVARCHAR(10)='',
@등록구분  int = 0,
@장소      varchar(80)=''
  
AS
set nocount on;

IF (@GBN='u' and not EXISTS	(
				SELECT	'1'
				FROM	SY_일정관리
				WHERE	사원번호 = @사원번호
				AND		일련번호 = @일련번호
			)
    )
	set @GBN = 'i'


IF @GBN = 's' BEGIN  -- 조회 

declare @lengthlen int = 10; --글길이 조절


 select * from (

   -- 회사전체 공지부분...-------------------------------------------------------
	select 사원번호,
			시작일자,
			시작시간,
			종료일자,
			종료시간,
			일정제목,
			일정내용,
			종일여부,
			일정순서,
			순서여부,
			
			CASE WHEN 종일여부 > 0 then ' [종일] '+(case when len(일정제목) > @lengthlen then left(일정제목,@lengthlen) +'..' else 일정제목 end)
			     ELSE ' ['+SUBSTRING(시작시간,1,2)+':'+SUBSTRING(시작시간,3,2)+'] '+ (case when len(일정제목) > @lengthlen then left(일정제목,@lengthlen) +'..' else 일정제목 end)
				 END  AS 간소일정,			


		 	@조회날짜 as 조회날짜,
			일련번호,
			datediff(d,시작일자,종료일자) as 일정기간,
			ROW_NUMBER() OVER( ORDER BY datediff(d,시작일자,종료일자) desc, 종료일자 desc,  일정순서 asc, 시작시간 asc ) 위치순서,
			색상, 등록구분, 장소 
	from SY_일정관리(nolock)
	 where --사원번호 = @사원번호  and 
	       (SUBSTRING(시작일자,1,6) = SUBSTRING(@조회날짜,1,6) or 종료일자 >= @조회날짜)
	   and 등록구분 = 1  -- 회사등록분,

	 UNION ALL 

	 -- 개인일정부분....----------------------------------------------------------
	 select 사원번호,
			시작일자,
			시작시간,
			종료일자,
			종료시간,
			일정제목,
			일정내용,
			종일여부,
			일정순서,
			순서여부,
			
			CASE WHEN 종일여부 > 0 then ' [종일] '+(case when len(일정제목) > @lengthlen then left(일정제목,@lengthlen) +'..' else 일정제목 end)
			     ELSE ' ['+SUBSTRING(시작시간,1,2)+':'+SUBSTRING(시작시간,3,2)+'] '+ (case when len(일정제목) > @lengthlen then left(일정제목,@lengthlen) +'..' else 일정제목 end)
				 END  AS 간소일정,			


		 	@조회날짜 as 조회날짜,
			일련번호,
			datediff(d,시작일자,종료일자) as 일정기간,
			ROW_NUMBER() OVER( ORDER BY datediff(d,시작일자,종료일자) desc, 종료일자 desc,  일정순서 asc, 시작시간 asc ) 위치순서,
			색상, 등록구분, 장소
	from SY_일정관리(nolock)
	 where 사원번호 = @사원번호  and (SUBSTRING(시작일자,1,6) = SUBSTRING(@조회날짜,1,6) or 종료일자 >= @조회날짜)
	  and 등록구분 = 0  -- 개인등록분,
	) A
	order by
	 일정기간 desc,
	 종료일자 desc,  일정순서 asc, 시작시간 asc 
	  

 END
 IF @GBN = 'h' BEGIN  -- 메인페이지에서 조회시 

	select  
			CASE WHEN 종일여부 > 0 then ' [종일] '+(case when len(일정제목) > 14 then left(일정제목,14) +'..' else 일정제목 end)
			     ELSE ' ['+SUBSTRING(시작시간,1,2)+':'+SUBSTRING(시작시간,3,2)+'] '+(case when len(일정제목) > 14 then left(일정제목,14) +'..' else 일정제목 end)
				 END AS 일정제목,

				 'URL(theme://images/ico_MAIN_Bullet.png)' as 이미지경로			
	  from SY_일정관리(nolock)
	 where 사원번호 = @사원번호 
	   and 종료일자 <= convert(varchar(8),getdate(),112)
     order by 시작시간 

 END


IF @GBN = 'i' BEGIN  -- 입력시,	
	 
		insert into SY_일정관리 (
			사원번호,
			시작일자,
			시작시간,
			종료일자,
			종료시간,
			일정제목,
			일정내용,
			일정순서,
			순서여부,
			종일여부,
			등록구분,
			장소,
			색상)
		values (
			@사원번호,
			@시작일자,
			@시작시간,
			@종료일자,
			@종료시간,
			@일정제목,
			@일정내용,
			@일정순서,
			@순서여부,
			@종일여부,
			isnull(@등록구분,0),
			@장소,
			@색상)
end
if @GBN = 'u' begin  -- 수정시
 
		update SY_일정관리
		set
			시작일자 = @시작일자,
			시작시간 = @시작시간,
			종료일자 = @종료일자,
			종료시간 = @종료시간,
			일정제목 = @일정제목,
			일정내용 = @일정내용,
			일정순서 = @일정순서,
			순서여부 = @순서여부,
			종일여부 = @종일여부,
			색상     = @색상,
			등록구분 = isnull(@등록구분,0),
			장소     = @장소,
			수정일자 = GETDATE()
		where 사원번호 = @사원번호 and 일련번호 = @일련번호
		
END
 

IF @GBN = 'd' BEGIN
	delete SY_일정관리 where 사원번호 = @사원번호 and 일련번호 = @일련번호
END
 