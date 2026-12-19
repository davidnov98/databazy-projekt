--Víťazstvá konštruktérov
SELECT constructor_name, wins FROM dbt_reporting.rpt_constructor_wins
ORDER BY wins DESC LIMIT 10;