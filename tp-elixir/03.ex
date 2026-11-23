defmodule FreelancerRates do
  @horas_por_dia 8.0
  @dias_faturaveis_por_mes 22

  def daily_rate(hourly_rate) do
    hourly_rate * @horas_por_dia
  end

  def apply_discount(before_discount, discount) do
    before_discount - before_discount * discount / 100
  end

  def monthly_rate(hourly_rate, discount) do
    hourly_rate
    |> daily_rate()
    |> Kernel.*(@dias_faturaveis_por_mes)
    |> apply_discount(discount)
    |> ceil()
  end

  def days_in_budget(budget, hourly_rate, discount) do
    diaria_com_desconto = hourly_rate |> daily_rate() |> apply_discount(discount)
    Float.floor(budget / diaria_com_desconto, 1)
  end
end
