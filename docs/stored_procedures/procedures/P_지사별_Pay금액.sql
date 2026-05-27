
-- 제휴사 급여리스트  -------------------------------------------------------------------
-- 2014.04.27
-- 제휴사 급여 리스트...( 수수료 항목별..) 
 
CREATE proc [dbo].[P_지사별_Pay금액]   
 @테이블명	varchar(100)   ='',
 @본부코드  varchar(10)    ='',
 @지사코드  varchar(10)    ='',
 @지점코드  varchar(10)    ='',
 @업적년월   varchar(10)   ='' 
as 
SET NOCOUNT ON;   

declare 
         @Pay_테이블명 varchar(50) = ''
        ,@회차_본문    varchar(100) = '' 
		,@본문         varchar(max) = ''
		,@본문2        varchar(max) = ''
		,@본문3        varchar(max) = ''
		,@파라메터     varchar(2000) = ''
		,@필드명       varchar(1000) = ''
		,@보험사코드   VARCHAR(10) = ''

create table #tmp_data(
초회지급액    numeric(18,0) default 0,
유지지급액    numeric(18,0) default 0,
수수료명  varchar(50) null
)

create table #임시필드명(
필드명  varchar(200) default ''
)


SELECT @Pay_테이블명 = 'Pay_'+@테이블명

 --보험사코드 조회
 SELECT @보험사코드 = CD_CODE 
  FROM SY_HRCODE  (NOLOCK) 
 WHERE CL_CODE = 'IS01' AND CD_CODE <> '*'
   AND LTRIM(RTRIM(STR_RELATION5)) = @테이블명

 --1.대상자료 임시저장
 select distinct 증권번호 
   into #tmp_rst 
   from Pay_증권번호별수수료 (NOLOCK) 
  where 업적년월 = @업적년월
    and (본부코드 like @본부코드+'%' and 본부코드 <> '')
    and 지사코드 like @지사코드+'%' 
    and 지점코드 like @지점코드+'%'
    and 제휴사 = @보험사코드
    and 구분 = '정상'
  


-- 테이블의 필드명
--※ MEGA GA 사용 : 지급용_XXXXXX : 수입수수료는 제외(지급에서만 사용됨)
  IF @Pay_테이블명 IN ('Pay_삼성화재','Pay_동부화재','Pay_롯데손보','Pay_메리츠화재','Pay_한화손보',
		               'Pay_현대해상','Pay_흥국화재','Pay_KB손보','Pay_MG손보')
  BEGIN
       INSERT INTO #임시필드명(필드명)
       select ' sum(isnull(['+a.name+'],0)) ,'''+a.name +''' '   AS 필드명
         from sys.columns a, sysobjects b
        where a.object_id = b.id
          and a.user_type_id = 108  -- 필드타입 numeric 인것만
          and b.name = @Pay_테이블명  
          and a.name not in ('보험료','환산보험료','일련번호','합계','효율성적','DGAP')
       	  and a.name NOT LIKE '지급용%'
       	  and (a.name <> '수금수수료' AND
       	       b.name IN ('Pay_삼성화재','Pay_동부화재','Pay_롯데손보','Pay_메리츠화재','Pay_한화손보',
       		              'Pay_현대해상','Pay_흥국화재','Pay_KB손보','Pay_MG손보')
       		   )  --수금수수료 칼럼 제외 (※2017.01.17 백성흠 추가)
  END
  ELSE
  BEGIN
       INSERT INTO #임시필드명(필드명)
       select ' sum(isnull(['+a.name+'],0)) ,'''+a.name +''' '   AS 필드명
         from sys.columns a, sysobjects b
        where a.object_id = b.id
          and a.user_type_id = 108  -- 필드타입 numeric 인것만
          and b.name = @Pay_테이블명  
          and a.name not in ('보험료','환산보험료','일련번호','합계','효율성적','DGAP')
       	  and a.name NOT LIKE '지급용%'
  END

--FETCH
------------------------------------------------------------//시작
DECLARE BB CURSOR FOR 
    
SELECT 필드명  FROM #임시필드명

OPEN BB;
	     		  
FETCH BB INTO  @필드명;
	     
while @@fetch_status <> -1
begin

    
 -- if @초회유지구분 = '초회'
   select @본문 = ' insert #tmp_data(초회지급액,수수료명)  select  '+  @필드명 +
                  ' from #tmp_rst a,'+ @Pay_테이블명 + ' b (NOLOCK)'+
                  ' where a.증권번호 = b.증권번호 '+
				  '   and left(replace(replace(b.계약일자,''/'',''''),''-'',''''),6) = '+left(@업적년월,6)+
                  '   and b.업적년월 = '''+@업적년월+''''
 -- else
     select @본문2 = ' insert #tmp_data(유지지급액,수수료명)  select  '+  @필드명 +
                  ' from #tmp_rst a,'+ @Pay_테이블명 + ' b (NOLOCK)'+
                  ' where a.증권번호 = b.증권번호 '+
				  '   and left(replace(replace(b.계약일자,''/'',''''),''-'',''''),6) <> '+left(@업적년월,6)+
                  '   and b.업적년월 = '''+@업적년월+''''

   Exec(@본문+@본문2)    
   
   FETCH BB INTO  @필드명;
	     
END
	     
CLOSE BB;
deallocate BB;  	   
------------------------------------------------------------//끝

--예외처리 값 포함
select 수수료명, sum(초회지급액) 초회지급액,sum(유지지급액) 유지지급액  
  from #tmp_data
 group by 수수료명
union all            --분담금 미반영분 반영(예외처리 등록건) (※2016.02.11 백성흠 작업)
select '예외처리' AS 수수료명, isnull(sum(지급액 - 공제액),0) AS 초회지급액, 0 AS 유지지급액
  from pay_수수료_예외처리2v   
 where 업적년월 = @업적년월
   and (본부코드 like @본부코드+'%' and 본부코드 <> '')
   and 지사코드 like @지사코드+'%' 
   and 지점코드 like @지점코드+'%'  
   and 보험사명 = @테이블명
   and 예외처리구분 = '수입'
   and 분담금반영여부 not in ('Y') and 과표여부 = 'Y'
   and isnull(지급액,0) - isnull(공제액,0) <> 0

