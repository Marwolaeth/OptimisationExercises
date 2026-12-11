# Describe Situation
#=
  Minimise total shipping cost for 100 tonnes of raw materials split between rail (linear cost) and road (nonlinear bulk-efficiency cost).
=#

# Select Packages
using JuMP
using Ipopt

# Select Model
model = Model(Ipopt.Optimizer)

# Define Variables
@variable(model, 0. ≤ x[1:2] ≤ 100.)
# @variable(model, 0. ≤ x[1:2] ≤ 100., start = 10.)
# @variable(model, 0. ≤ x[1:2] ≤ 100., start = 80.)
set_start_value.(x, [90., 10.])
set_start_value.(x, [77., 23.])

# Define Constraints
@constraint(model, supply, sum(x) ≥ 100.)

# Set Objective
@objective(model, Min, 40x[1] + 55x[2] - 0.6x[2]^2 + 0.004x[2]^3)

# Run Solver
optimize!(model)

# Display Results
objective_value(model)
value(x)
value(supply)

# Report Conclusion
#=
  The global minimum shipping cost of £3,396.45 is achieved by transporting 14.6 tonnes by rail and 85.4 tonnes by road (saving £603.55 compared to the rail-only local minimum of £4,000.00).
=#

# Visualise Conclusion (for nonlinear)
using Plots

function shipping_cost(x₁::Float64; total::Float64=100.)
    x₂::Float64 = total - x₁
    40x₁ + 55x₂ - 0.6x₂^2 + 0.004x₂^3
end

rail = 0:0.1:100.
costs = shipping_cost.(rail)

road = 0:0.1:100.
road_costs = [55x - 0.6x^2 + 0.004x^3 for x ∈ road]
cost_per_tonne = road_costs ./ road

plt_road = plot(
    road, cost_per_tonne,
    linewidth=2.5, colour="#7b003a", label=nothing,
    xlabel="Shipping Amount (tonnes)",
    ylabel="Shipping Cost per 1 Tonne (£)",
    title="1 Tonne Shipping Cost by Shipping Amount (Road)"
)

plt = plot(
    rail, costs,
    linewidth=2.5, colour="#7b003a", label="Total Cost",
    xlabel="Rail Allocation (tonnes) — [Road = 100 − Rail]",
    ylabel="Total Shipping Cost (£)",
    title="Total Shipping Cost by Modal Split\n(100-Tonne Shipment)"
)
vline!(
    plt, [value(x)[1]],
    linestyle=:dash, colour="#95bfe5",
    label="Global Optimum (£3,396.45)"
)