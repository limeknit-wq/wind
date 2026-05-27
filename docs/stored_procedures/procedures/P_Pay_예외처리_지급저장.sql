/*
  - 예외처리_지급 저장 proc
    45개의 필드를 임의로 만들어 놓고, 값이 있는것만 처리한다.
   - IC,Kim
   - 2017.07.17 
*/
-- P_Pay_예외처리_지급저장 '','201705','140312',     10,0,0,10,20,0,0,0,   0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'ADMIN'


-- P_Pay_예외처리_지급저장 'i',N'201705',N'100313',0,10,0,0,0,0,0,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,N'ADMIN'

--  select * from Pay_예외처리_지급 


CREATE proc [dbo].[P_Pay_예외처리_지급저장]
	@구분         varchar(1) = 'i',
	@업적년월     varchar(6) = '',
	@사원코드     varchar(10)='',

	@Column0      numeric(18,0)=0,
	@Column1      numeric(18,0)=0,
	@Column2      numeric(18,0)=0,
	@Column3      numeric(18,0)=0,
	@Column4      numeric(18,0)=0,
	@Column5      numeric(18,0)=0,
	@Column6      numeric(18,0)=0,
	@Column7      numeric(18,0)=0,
	@Column8      numeric(18,0)=0,
	@Column9      numeric(18,0)=0,
	@Column10      numeric(18,0)=0,
	 
	@Column11      numeric(18,0)=0,
	@Column12      numeric(18,0)=0,
	@Column13      numeric(18,0)=0,
	@Column14      numeric(18,0)=0,
	@Column15      numeric(18,0)=0,
	@Column16      numeric(18,0)=0,
	@Column17      numeric(18,0)=0,
	@Column18      numeric(18,0)=0,
	@Column19      numeric(18,0)=0,
	@Column20      numeric(18,0)=0,
	 
	@Column21      numeric(18,0)=0,
	@Column22      numeric(18,0)=0,
	@Column23      numeric(18,0)=0,
	@Column24      numeric(18,0)=0,
	@Column25      numeric(18,0)=0,
	@Column26      numeric(18,0)=0,
	@Column27      numeric(18,0)=0,
	@Column28      numeric(18,0)=0,
	@Column29      numeric(18,0)=0,
	@Column30      numeric(18,0)=0,
 
	@Column31      numeric(18,0)=0,
	@Column32      numeric(18,0)=0,
	@Column33      numeric(18,0)=0,
	@Column34      numeric(18,0)=0,
	@Column35      numeric(18,0)=0,
	@Column36      numeric(18,0)=0,
	@Column37      numeric(18,0)=0,
	@Column38      numeric(18,0)=0,
	@Column39      numeric(18,0)=0,
	@Column40      numeric(18,0)=0,
	@등록사원코드  varchar(10)='',
	@항목구분      varchar(10) = ''
as
  set nocount on;

      declare @MSG varchar(100)
	  ,		  @점포코드 varchar(10) = ''
	  ,		  @점포명 varchar(100) = ''

	  SELECT @점포코드 = isnull(지사,'')
	  ,		 @점포명   = isnull(지사명,'')
	  FROM 사원마스터_시점별V
	  WHERE 사원코드 = @사원코드
	  AND @업적년월 BETWEEN 시작년월 AND 종료년월
    
      -- 예외처리 마감여부 체크...
	  if  exists(select 1 from 마감마스터 where 업적년월 =@업적년월 and 예외처리마감_지급 ='T') 
	  BEGIN
				SET @MSG = '업적년월 [' + @업적년월 +  ']의 예외처리[지급]이 마감처리되었습니다. 관리자에게 문의하세요.';

				RAISERROR(@MSG,16,-1)
				RETURN
	  END

	  -- 지사마감 체크 추가 20181130
        if exists (
			select  'X'
			from	수수료마감 (nolock)
			where	업적월		= @업적년월
			and		점포코드	= @점포코드
			and		ISNULL(지사마감,'N')	= 'Y'
        )
		begin
			SET @MSG = '지사 [' + @점포명 + ']의 지사마감이 완료되어 처리할 수 없습니다.';
			RAISERROR(@MSG,16,-1)
			RETURN
		end


		set @항목구분 = isnull(@항목구분,'')

           select @업적년월 업적년월,@사원코드 사원코드,항목코드,수당항목명 as 항목필드, 
		          '@Column'+ convert(varchar(2),(ROW_NUMBER() over(order by 항목구분,지급일자,항목코드) -1)) as 컬럼명, 0 금액
			 into #tmp_항목관리  -- drop table #tmp_항목관리
             from Pay_예외처리_지급_마스터v a  
            where 업적년월 = @업적년월 
			  and 항목구분 like @항목구분+'%'
            ORDER BY 항목구분 , 지급일자, 항목코드   


       --   select * from #tmp_항목관리 

          -- 변수값과 실제값 변경적용...//////////////////////////////////////////////////////////////
             update a set 금액 = isnull(@Column0,0) from #tmp_항목관리 a where 컬럼명 = '@Column0'

             update a set 금액 = isnull(@Column1,0)  from #tmp_항목관리 a where 컬럼명 = '@Column1'
             update a set 금액 = isnull(@Column2,0)  from #tmp_항목관리 a where 컬럼명 = '@Column2'
             update a set 금액 = isnull(@Column3,0)  from #tmp_항목관리 a where 컬럼명 = '@Column3'
             update a set 금액 = isnull(@Column4,0)  from #tmp_항목관리 a where 컬럼명 = '@Column4'
             update a set 금액 = isnull(@Column5,0)  from #tmp_항목관리 a where 컬럼명 = '@Column5'
             update a set 금액 = isnull(@Column6,0)  from #tmp_항목관리 a where 컬럼명 = '@Column6'
             update a set 금액 = isnull(@Column7,0)  from #tmp_항목관리 a where 컬럼명 = '@Column7'
             update a set 금액 = isnull(@Column8,0)  from #tmp_항목관리 a where 컬럼명 = '@Column8'
             update a set 금액 = isnull(@Column9,0)  from #tmp_항목관리 a where 컬럼명 = '@Column9'
             update a set 금액 = isnull(@Column10,0) from #tmp_항목관리 a where 컬럼명 = '@Column10'
             update a set 금액 = isnull(@Column11,0) from #tmp_항목관리 a where 컬럼명 = '@Column11'
             update a set 금액 = isnull(@Column12,0) from #tmp_항목관리 a where 컬럼명 = '@Column12'
             update a set 금액 = isnull(@Column13,0) from #tmp_항목관리 a where 컬럼명 = '@Column13'
             update a set 금액 = isnull(@Column14,0) from #tmp_항목관리 a where 컬럼명 = '@Column14'
             update a set 금액 = isnull(@Column15,0) from #tmp_항목관리 a where 컬럼명 = '@Column15'
             update a set 금액 = isnull(@Column16,0) from #tmp_항목관리 a where 컬럼명 = '@Column16'
             update a set 금액 = isnull(@Column17,0) from #tmp_항목관리 a where 컬럼명 = '@Column17'
             update a set 금액 = isnull(@Column18,0) from #tmp_항목관리 a where 컬럼명 = '@Column18'
             update a set 금액 = isnull(@Column19,0) from #tmp_항목관리 a where 컬럼명 = '@Column19'
             update a set 금액 = isnull(@Column20,0) from #tmp_항목관리 a where 컬럼명 = '@Column20'
             update a set 금액 = isnull(@Column21,0) from #tmp_항목관리 a where 컬럼명 = '@Column21'
             update a set 금액 = isnull(@Column22,0) from #tmp_항목관리 a where 컬럼명 = '@Column22'
             update a set 금액 = isnull(@Column23,0) from #tmp_항목관리 a where 컬럼명 = '@Column23'
             update a set 금액 = isnull(@Column24,0) from #tmp_항목관리 a where 컬럼명 = '@Column24'
             update a set 금액 = isnull(@Column25,0) from #tmp_항목관리 a where 컬럼명 = '@Column25'
             update a set 금액 = isnull(@Column26,0) from #tmp_항목관리 a where 컬럼명 = '@Column26'
             update a set 금액 = isnull(@Column27,0) from #tmp_항목관리 a where 컬럼명 = '@Column27'
             update a set 금액 = isnull(@Column28,0) from #tmp_항목관리 a where 컬럼명 = '@Column28'
             update a set 금액 = isnull(@Column29,0) from #tmp_항목관리 a where 컬럼명 = '@Column29'
             update a set 금액 = isnull(@Column30,0) from #tmp_항목관리 a where 컬럼명 = '@Column30'
             update a set 금액 = isnull(@Column31,0) from #tmp_항목관리 a where 컬럼명 = '@Column31'
             update a set 금액 = isnull(@Column32,0) from #tmp_항목관리 a where 컬럼명 = '@Column32'
             update a set 금액 = isnull(@Column33,0) from #tmp_항목관리 a where 컬럼명 = '@Column33'
             update a set 금액 = isnull(@Column34,0) from #tmp_항목관리 a where 컬럼명 = '@Column34'
             update a set 금액 = isnull(@Column35,0) from #tmp_항목관리 a where 컬럼명 = '@Column35'
             update a set 금액 = isnull(@Column36,0) from #tmp_항목관리 a where 컬럼명 = '@Column36'
             update a set 금액 = isnull(@Column37,0) from #tmp_항목관리 a where 컬럼명 = '@Column37'
             update a set 금액 = isnull(@Column38,0) from #tmp_항목관리 a where 컬럼명 = '@Column38'
             update a set 금액 = isnull(@Column39,0) from #tmp_항목관리 a where 컬럼명 = '@Column39'
             update a set 금액 = isnull(@Column40,0) from #tmp_항목관리 a where 컬럼명 = '@Column40'
          --/////////////////////////////////////////////////////////////////////////////////
    
	if @구분 = 'i' begin

	       -- 금액 0 된거 삭제
		   delete a
		   from Pay_예외처리_지급 a
		   inner join #tmp_항목관리 b on a.업적년월 = b.업적년월 and a.항목코드 = b.항목코드 and a.사원코드 = b.사원코드 and b.금액 = 0
		   
		   -- 금액 0 건 삭제
		   delete from #tmp_항목관리 where 금액 = 0
		   
		   update a
		      set 금액 = b.금액, 수정사원코드 = @등록사원코드, 수정일자 = getdate()
		     from Pay_예외처리_지급 a
		    inner join #tmp_항목관리 b on a.업적년월 = b.업적년월 and a.항목코드 = b.항목코드 and a.사원코드 = b.사원코드
			where isnull(a.금액,0) <> b.금액		-- 금액이 틀린건만 처리
	      
		 
          insert into Pay_예외처리_지급(업적년월,사원코드,항목코드,금액,등록사원코드,등록일자,수정사원코드,수정일자)
          select 업적년월, 사원코드, 항목코드, 금액, @등록사원코드, getdate(),@등록사원코드,getdate() 
		    from #tmp_항목관리 a
		   where isnull(금액,0) <> 0
		     and not exists( select 'x' from Pay_예외처리_지급 where 업적년월 = a.업적년월 and 항목코드 = a.항목코드 and 사원코드 = a.사원코드)
   
     end

	 if @구분  ='d'
	    delete Pay_예외처리_지급 where 업적년월 = @업적년월 and 사원코드 = @사원코드

		   