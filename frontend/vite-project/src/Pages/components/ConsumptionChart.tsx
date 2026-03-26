import { LineChart, Line, XAxis, YAxis, Tooltip, Legend, ResponsiveContainer } from "recharts";

type DataPoint = {
  date: string;
  consumption: number;
  baseline: number;
};

const ConsumptionChart: React.FC<{ data: DataPoint[] }> = ({ data }) => (
  <ResponsiveContainer width="100%" height={300}>
    <LineChart data={data}>
      <XAxis dataKey="date" />
      <YAxis />
      <Tooltip />
      <Legend />
      <Line type="monotone" dataKey="consumption" stroke="#8884d8" name="Actual" />
      <Line type="monotone" dataKey="baseline" stroke="#82ca9d" name="Baseline" />
    </LineChart>
  </ResponsiveContainer>
);

export default ConsumptionChart;