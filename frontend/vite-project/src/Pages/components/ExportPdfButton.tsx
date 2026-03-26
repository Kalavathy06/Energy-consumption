import jsPDF from "jspdf";
import "jspdf-autotable";

type ReportRow = { date: string; consumption: number; baseline: number; anomaly: boolean };

const ExportPdfButton: React.FC<{ data: ReportRow[] }> = ({ data }) => {
  const handleExport = () => {
    const doc = new jsPDF();
    doc.text("Consumption Report", 10, 10);
    doc.autoTable({
      head: [["Date", "Consumption", "Baseline", "Anomaly"]],
      body: data.map(row => [
        row.date,
        row.consumption,
        row.baseline,
        row.anomaly ? "Yes" : "No"
      ]),
    });
    doc.save("consumption_report.pdf");
  };

  return <button onClick={handleExport}>Export as PDF</button>;
};

export default ExportPdfButton;