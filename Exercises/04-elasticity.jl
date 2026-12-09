# Describe Situation
#=
    Set optimal retail prices (p₁, p₂) for two software tiers—Standard Plan and Pro Plan—to maximise total monthly profit.
=#

# Select Packages
using JuMP
using Ipopt

# Select Model
model = Model(Ipopt.Optimizer)

# Define Constants
tiers = [:Standard, :Pro]
fixed_cost = [10., 25.]
fixed_cost_dict = Dict{Symbol,Float64}(
    tiers[i] => fixed_cost[i] for i ∈ eachindex(tiers)
)
server_max::Int64 = 1_100

# Define Variables
# @variable(model, p[tiers] ≥ 0.)
# @expression(
#     model, q₁,
#     1200 - 15p[:Standard] + 4p[:Pro]
# )
# @expression(
#     model, q₂,
#     800 + 3p[:Standard] - 10p[:Pro]
# )

@variable(model, p[1:2] ≥ 0.)
@expression(
    model, q,
    [1200 - 15p[1] + 4p[2], 800 + 3p[1] - 10p[2]]
)

# Define Constraints
# @constraints(
#     model,
#     begin
#         standard_subscribers, q₁ ≥ 0
#         pro_subscribers, q₂ ≥ 0
#         capacity, q₁ + q₂ ≤ server_max
#     end
# )

@constraint(model, subscribers, q ≥ 0)
@constraint(model, capacity, sum(q) ≤ server_max)
@constraint(model, positioning, p[2] ≥ p[1] + 20.)

# Set Objective
@objective(
    model, Max,
    p'q - (q'fixed_cost + 0.01q[2]^2)
)
# Run Solver
optimize!(model)

# Display Results
objective_value(model)
value(p)
value(subscribers)
value.(q)
sum(value.(q))

# Realistic Results
prices = [57.03, 77.03]
customers = round.(Int64, [1200-15prices[1]+4prices[2], 800+3prices[1]-10prices[2]])
profit = prices'customers - (customers'fixed_cost + 0.01customers[2]^2)

# Report Conclusion
#=
  The maximum expected monthly profit of £41,949 can be achieved by setting the Standard Plan price at £57.03 (653 subscribers) and the Pro Plan price at £77.03 (201 subscribers).
=#

# Visualise Conclusion (for nonlinear)
using Plots

function pr(
    p₁::Float64;
    positioning_margin::Float64=20.,
    standard_cost::Float64=10.,
    pro_cost::Float64=25.
)
    p₂ = p₁ + positioning_margin
    q₁ = 1200 - 15p₁ + 4p₂
    q₂ = 800 + 3p₁ - 10p₂

    p₁*q₁ + p₂*q₂ - (q₁ * standard_cost + q₂ * pro_cost + 0.01q₂^2)
end

p₁ = 10.0:0.1:80.0
profits = pr.(p₁)

plt = plot(
    p₁, profits,
    linewidth=2.5, colour=:red4, label="Expected Profit",
    xlabel="Standard Tier Price (£)", ylabel="Expected Monthly Profit (£)",
    title="Profit vs. Tier Price"
)
vline!(plt, [value(p)[1]], linestyle=:dash, colour=:crimson, label="Optimal Value")
